class_name LayerGraph
extends Graph
## A Graph organized into Layers of Cells.

var _ticks_since_series_change := 0

## Live copy of schema data, can be modified at runtime.
# Parent provides a generic GraphSchema; narrow its type for type-safety and autocomplete
@onready var data := schema.duplicate_deep(Resource.DEEP_DUPLICATE_ALL) as LayerGraphSchema
## Stores the previous series so we can choose to not charge layers for Cells that didn't change
## but are now outside the series.
@onready var _previous_series: Array[Constants.SPNPitch] = data.series


func _ready() -> void:
	# Set up self
	vertical = true
	name = str(get_parent().get_children().find(self)) + "-LAYERGRAPH"
	add_theme_constant_override(&"separation", data.layer_spacing)
	SignalBus.reset_pressed.connect(
		func() -> void:
			data = schema
			_create_layers()
	)
	visibility_layer = 3
	_create_layers()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var iemb: InputEventMouseButton = event
		if iemb.button_index == MOUSE_BUTTON_RIGHT:
			var layer_under_mouse: Layer
			for layer: Layer in get_layers():
				if layer.get_rect().has_point(iemb.position):
					layer_under_mouse = layer
					break
			SignalBus.context_menu_requested.emit(iemb.global_position, [self, layer_under_mouse] as Array[Control])


## Called from Main on clock timeout.
func update() -> void:
	if data.series != _previous_series:
		_ticks_since_series_change = 0
		_previous_series = data.series
	else:
		_ticks_since_series_change += 1

	var points: float = data.budget
	# Account for costs of already active Cells
	for layer: Layer in get_layers():
		if layer.active_cell: # Probably a more OO way to do this
			if layer.active_cell.pitch not in data.series:
				points -= calculate_cost(layer.active_cell, layer.data.register)

	# Update master volume
	data.master_volume += randfn(0.0, data.master_max_increment / 3.0) # Normal distribution

	# Update Layers
	for layer: Layer in get_layers():
		points = layer.process_input(points)

	_update_links()

	Debug.graph_update_finished.emit(self, data.budget, points)


func add_layer(layer: Layer) -> void:
	add_child(layer)
	move_child(layer, 0)
	layer.active_cell_changed.connect(_update_links)


func remove_layer(layer: Layer) -> void:
	var schema_idx: int = data.layer_schemas.find(layer.schema)
	data.layer_schemas.remove_at(schema_idx)
	layer.queue_free()


## Determines the cost of a cell based on its Layer's register and this graph's current series.
func calculate_cost(cell: Cell, register: Constants.Register) -> float:
	var cost := 0.0
	if (
		cell.pitch not in data.series
		and cell.last_move < _ticks_since_series_change # Don't charge Cells that are out-of-series only because the series/tonic changed
	):
		cost += data.non_series_base_cost * data.register_cost_scalars[register]
	if register == Constants.Register.BASS:
		return cost # Don't need to consider chord if this is the bass
	# Get chord based on bass (treat bass as root, look up within key)

	# Find nearest chord with new bass pitch as root (if no series)
	# Get all active pitches as their base pitch classes
	#var active_pcs: Array[int]
	#var root_pc: int
	#for layer: Layer in get_layers():
		#if layer.data.register == Constants.Register.BASS:
			#root_pc = layer.active_cell.pitch % 12
		#else:
			#active_pcs.append(layer.active_cell.pitch % 12)
#
	#for chord_type: Constants.ChordType in Constants._HARMONIC_PITCH_PATTERNS:
		#var harmonic_pcs: Array[int] = Constants._HARMONIC_PITCH_PATTERNS[chord_type]
		#var total_distance := 0 # Total distance all voices would move to reach this chord
		#for pc: int in active_pcs:
			#var nearest_hpc_dist := 7 # Initial value must be 7+
			#for hpc: int in harmonic_pcs:
				#var dist_to_hpc: int = min((hpc - pc) % 12, (pc - hpc) % 12)
				#if dist_to_hpc < nearest_hpc_dist:
					#nearest_hpc_dist = dist_to_hpc
			#total_distance += nearest_hpc_dist


	# Add non-chord cost

	return cost


## Called from Main to get data of current Graph config.
func export_data() -> LayerGraphSchema:
	data.layer_schemas.clear()
	for layer: Layer in get_children():
		data.layer_schemas.push_front(layer.export_data())
	return data


## Returns this LayerGraph's Layers in the order that they are defined in the LayerGraphSchema. Due
## to the strict ordering enforced by VBoxContainer, this is NOT tree order.
func get_layers() -> Array[Layer]:
	var layers: Array[Layer]
	layers.assign(get_children())
	layers.reverse()
	return layers


func set_data(property: String, new_value: Variant) -> void:
	if property in [
		"budget",
		"duration_bias_strength",
		"non_series_base_cost",
		"non_series_resolution_bonus_scalar",
		"series_type",
		"series_bonus",
		"stepwise_motion_bias",
		"stepwise_resolution_bonus",
		"tonic",
	]:
		data.set(property, new_value)
	else:
		match property:
			"layer_spacing":
				data.layer_spacing = new_value
				add_theme_constant_override(&"separation", new_value)
			"register_cost_scalars":
				data.register_cost_scalars[new_value[0]] = new_value[1]
			"register_duration_biases":
				data.register_duration_biases[new_value[0]] = new_value[1]
			_:
				printerr("Layer " + name + " set_data(): Property not found (" + property + ")")
				return
	SignalBus.automaton_data_changed.emit()


func _create_layers() -> void:
	for child: Node in get_children():
		child.free()

	# Set up layers
	for layer_schema: LayerSchema in data.layer_schemas:
		var new_layer := Layer.new()
		new_layer.schema = layer_schema
		add_layer(new_layer)
	add_theme_constant_override(&"separation", data.layer_spacing)


func _update_links() -> void:
	var active_cells: Array[Cell] = []
	for layer: Layer in get_layers():
		active_cells.append(layer.active_cell)
	SignalBus.chain_updated.emit(self, active_cells)
