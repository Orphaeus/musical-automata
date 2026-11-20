class_name Layer
extends HBoxContainer
## A 1-dimensional group of Cells that takes inputs and produces outputs.

# Only used outside of update loop for now
signal active_cell_changed()

const _CELL = preload("uid://cq7uej5iw1y51")

## Which of the Layer's Cells is currently active.
var active_cell: Cell
var schema: LayerSchema # Provided by parent at creation (but before entering tree)

var _audio_bus_name := ""
var _my_cells: Array[Cell] = []
var _my_cells_button_group := ButtonGroup.new()
var _my_cells_costs: Array[float] = []
var _my_cells_weights: Array[float] = []

## Live copy of schema data, can be modified at runtime.
@onready var data: LayerSchema = schema

@onready var _my_graph := get_parent() as LayerGraph
@onready var _duration_ticks_remaining := 8 # TODO: Make this randomly determined based on parent graph register settings
@onready var _volume: float = _my_graph.data.master_volume:
	set(new_value):
		_volume = clampf(new_value, Constants.MIN_VOLUME, Constants.MAX_VOLUME)


func _ready() -> void:
	# Set up self
	_set_name()
	#_audio_bus_name = _my_graph.name + " " + name
	SignalBus.clear_pressed.connect(func() -> void: active_cell = null)
	_my_cells_button_group.allow_unpress = true
	add_theme_constant_override(&"separation", data.cell_spacing as int)
	visibility_layer = 3

	_create_cells()


## Called by parent Graph. Receives a number of points and returns that number minus any spent.
func process_input(points_remaining: float) -> float:
	_duration_ticks_remaining -= 1
	var next_active_cell: Cell = active_cell
	if _duration_ticks_remaining and active_cell:
		active_cell.last_move += 1
	else:
		# Calculate each cell's cost and weight
		for i: int in range(_my_cells.size()):
			var cell: Cell = _my_cells[i]
			var cost: float = _my_graph.calculate_cost(cell, data.register)
			_my_cells_costs[i] = cost
			var weight := 0.0
			if cost <= points_remaining:
				weight = 1.0
				if active_cell: # In case this layer is inactive
					# Adjust weight based on distance from active cell
					var delta: int = abs(i - _my_cells.find(active_cell))
					# Exponential decay formula: Initial value * (1 - rate) ** time
					var bonus: float = _my_graph.data.max_stepwise_bonus * (1 - _my_graph.data.stepwise_bonus_decay_rate) ** delta
					if bonus > _my_graph.data.min_stepwise_bonus_fract * _my_graph.data.max_stepwise_bonus:
						weight += bonus
					if delta == 1 and cell.pitch in _my_graph.data.series:
						# Extra bonus to encourage resolution to nearby series notes
						if active_cell.pitch not in _my_graph.data.series:
							# Extra bonus if current pitch isn't in series
							weight += _my_graph.data.stepwise_resolution_bonus * _my_graph.data.non_series_resolution_bonus_scalar
						else:
							weight += _my_graph.data.stepwise_resolution_bonus

				# Adjust weight based on presence in _my_graph's selected series.
				if cell.pitch in _my_graph.data.series:
					weight += _my_graph.data.series_bonus

			_my_cells_weights[i] = weight

		# Pick a cell to activate
		var p: int = _pick_random_weighted(_my_cells_weights)
		next_active_cell = _my_cells[p]
		points_remaining -= _my_cells_costs[p]

		# Choose new duration
		var duration_weights: Array[float] = []
		var num_durations: int = Constants.Duration.values().size()
		duration_weights.resize(num_durations)
		var weights_bonuses: Array[float]
		weights_bonuses.resize(num_durations)
		# Selection is biased toward a specific duration in the list. Here we convert the normalized
		# bias position value to an index in the array.
		var bias_index: int = ceil(num_durations * _my_graph.data.register_duration_biases[data.register]) - 1
		# Bias position gets greatest bonus, diminishing bonuses extend two steps in either direction.
		for i: int in range(bias_index - 2, bias_index + 3):
			if i == bias_index:
				weights_bonuses[i] = _my_graph.data.duration_bias_strength
			elif i in range(0, weights_bonuses.size()):
				# Modfies how strongly the bonus is affected by distance from the bias index
				var decay_scalar := 2.0
				# Assign this duration some fraction of the maximum bias strength
				weights_bonuses[i] = _my_graph.data.duration_bias_strength / (decay_scalar * abs(bias_index - i))
		for i: int in range(num_durations):
			duration_weights[i] = 1 + weights_bonuses[i]

		var new_duration_idx: int = _pick_random_weighted(duration_weights)
		_duration_ticks_remaining = Constants.Duration.values()[new_duration_idx]

	# Adjust volume
	var increment: float = randfn(0.0, _my_graph.data.layer_max_increment / 3.0) # Normal distribution
	_volume = lerp(_volume + increment, _my_graph.data.master_volume, _my_graph.data.master_influence)
	next_active_cell.set_volume(_volume)

	active_cell = next_active_cell
	active_cell.button_pressed = true  # ButtonGroup handles deactivating previous cell

	Debug.layer_update_finished.emit(self, _my_graph.data.series, _my_cells_costs[_my_cells.find(active_cell)], _volume, _my_cells_weights)

	return points_remaining


## Returns this Layer's children as a typed array of Cells.
func get_cells() -> Array[Cell]:
	var cells: Array[Cell]
	cells.assign(get_children())
	return cells


## Fills the Layer with a row of Cells determined by data.pitches.
func _create_cells() -> void:
	for cell: Cell in _my_cells:
		cell.free()
	_my_cells.clear()

	for pitch: Constants.SPNPitch in data.pitches:
		var new_cell: Cell = _CELL.instantiate()
		new_cell.pitch = pitch
		add_child(new_cell)
		_my_cells.append(new_cell)
		if pitch == data.starting_pitch:
			new_cell.button_pressed = true # Must be after enter tree (see _on_toggled())
			active_cell = new_cell
		new_cell.set_audio_bus(_audio_bus_name)
		new_cell.set_oscillator(Oscillators.get_oscillator(data.oscillator))
		new_cell.button_group = _my_cells_button_group
		new_cell.toggled.connect(
			func(toggled_on: bool) -> void:
				active_cell = new_cell
				active_cell_changed.emit()
		)

	_my_cells_weights.resize(_my_cells.size())
	_my_cells_weights.fill(0)
	_my_cells_costs.resize(_my_cells.size())
	_my_cells_costs.fill(0)


func export_data() -> LayerSchema:
	if active_cell:
		data.starting_pitch = active_cell.pitch
	else:
		data.starting_pitch = data.pitches[0]
	return data


## Called when changes are made to this Layer from the edit menu.
func set_data(property: String, new_value: Variant) -> void:
	match property:
		"ambitus":
			data.ambitus = new_value
			_create_cells()
		"cell_spacing":
			data.cell_spacing = new_value
			add_theme_constant_override(&"separation", new_value)
		"oscillator":
			data.oscillator = new_value
			for cell: Cell in _my_cells:
				cell.set_oscillator(Oscillators.get_oscillator(new_value))
		"register":
			data.register = new_value
			_set_name()
		"starting_pitch":
			data.starting_pitch = new_value
			for cell: Cell in _my_cells:
				if cell.pitch == new_value:
					cell.button_pressed = true
					active_cell = cell
					break
		_:
			printerr("Layer " + name + " set_data(): Property not found (" + property + ")")
			return
	SignalBus.automaton_data_changed.emit()


func _pick_random_weighted(weights: Array[float]) -> int:
	var weights_sum := 0.0
	for weight: float in weights:
		weights_sum += weight
	var pick := randf_range(0, weights_sum)
	var sum := weights[0]
	var i: int = 0
	while sum < pick:
		i += 1
		sum += weights[i]
	return i


func _set_name() -> void:
	name = "{}-{}".format([get_parent().get_children().find(self), Constants.Register.keys()[data.register]], "{}")
