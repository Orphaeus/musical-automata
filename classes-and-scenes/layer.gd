class_name Layer
extends HBoxContainer
## A 1-dimensional group of Cells that takes inputs and produces outputs.

const _CELL = preload("uid://cq7uej5iw1y51")

## Which of the Layer's Cells is currently active.
var active_cell: Cell
var schema: LayerSchema # Provided by parent at creation (but before entering tree)

var _audio_bus_name := ""
var _my_cells: Array[Cell] = []
var _my_cells_button_group := ButtonGroup.new()

## Live copy of schema data, can be modified at runtime.
@onready var data: LayerSchema = schema

@onready var _my_graph := get_parent() as LayerGraph
@onready var _duration_ticks_remaining := 8 # TODO: Make this randomly determined based on parent graph register settings
@onready var _volume: float = _my_graph.data.master_volume:
	set(new_value):
		_volume = clampf(new_value, 0.0, Constants.MAX_VOLUME)


func _ready() -> void:
	# Set up self
	_set_name()
	#_audio_bus_name = _my_graph.name + " " + name
	SignalBus.clear_pressed.connect(func() -> void: active_cell = null)
	_my_cells_button_group.allow_unpress = true
	add_theme_constant_override(&"separation", data.cell_spacing as int)

	_create_cells()


## Called by parent Graph. Receives a number of points and returns that number minus any spent.
func process_input(points_remaining: float) -> float:
	_duration_ticks_remaining -= 1
	if _duration_ticks_remaining and active_cell:
		active_cell.last_move += 1
	else:
		# Calculate each cell's cost
		var affordable_cells: Array[Cell] = []
		var affordable_cell_costs: Array[int] = []
		var spent := 0.0 # DEBUG
		for cell: Cell in _my_cells:
			var cost: float = _my_graph.calculate_cost(cell, data.register)
			if cost <= points_remaining:
				affordable_cells.append(cell)
				affordable_cell_costs.append(cost)

		if affordable_cells:
			# Assign each cell's probability of being considered
			# TODO: Currently, the active cell has the greatest weight (all else being equal).
			# Reduce to make this equal to that of its neighbors?

			var weights: Array[float] = []
			for cell: Cell in affordable_cells:
				var weight := 1.0
				if active_cell: # In case this layer is inactive
					# Adjust weight based on distance from active cell
					var delta: int = abs(_my_cells.find(cell) - _my_cells.find(active_cell))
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

				weights.append(weight)

			# Pick a cell to activate
			var i: float = _pick_random_weighted(weights)
			active_cell = affordable_cells[i] # ButtonGroup handles deactivating previous cell
			active_cell.button_pressed = true
			points_remaining -= affordable_cell_costs[i]
			spent = affordable_cell_costs[i] # DEBUG

			for cell: Cell in _my_cells:
				Debug.in_series_changed.emit(name, cell.name, cell.pitch in _my_graph.data.series)
				if cell in affordable_cells:
					Debug.weight_changed.emit(name, cell.name, weights[affordable_cells.find(cell)], weights.max())
		Debug.points_spent.emit(self, spent)

		#region Clean this shit up lol
		# Choose new duration
		var duration_weights: Array[float] = []
		var num_durations: int = Constants.Duration.values().size()
		duration_weights.resize(num_durations)
		var weights_bonuses: Array[float]
		weights_bonuses.resize(num_durations)
		# Bias position gets greatest bonus, diminishing bonuses extend two steps in either direction
		var bias_index: int = ceil(num_durations * _my_graph.data.register_duration_biases[data.register]) - 1
		for i: int in range(bias_index - 2, bias_index + 3):
			if i == bias_index:
				weights_bonuses[i] = _my_graph.data.duration_bias_strength
			elif i in range(weights_bonuses.size()):
				# 1.5 is arbitrary, just needs to be greater than 1 so the denominator is greater
				# than 1 even within 1 step of the bias index
				weights_bonuses[i] = _my_graph.data.duration_bias_strength * (1 / (2 * abs(bias_index - i)))
		for i: int in range(num_durations):
			duration_weights[i] = 1 + weights_bonuses[i]

		var new_duration_idx: int = _pick_random_weighted(duration_weights)
		_duration_ticks_remaining = Constants.Duration.values()[new_duration_idx]
		#endregion

	# Adjust volume
	var increment: float = randfn(0.0, _my_graph.data.layer_max_increment / 3.0) # Normal distribution
	_volume = lerp(_volume + increment, _my_graph.data.master_volume, _my_graph.data.master_influence)
	active_cell.set_volume(_volume)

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
