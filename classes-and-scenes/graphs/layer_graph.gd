class_name LayerGraph
extends Graph
## A Graph organized into Layers of Cells.

var _ticks_since_series_pitches_change := 0

## Live copy of schema data, can be modified at runtime.
# Parent provides a generic GraphSchema; narrow its type for type-safety and autocomplete
@onready var data := schema.duplicate_deep(Resource.DEEP_DUPLICATE_ALL) as LayerGraphSchema
## Stores the previous series so we can choose to not charge layers for Cells that didn't change
## but are now outside the series.
@onready var _previous_series_pitches: Array[Constants.SPNPitch] = data.series_pitches


func _ready() -> void:
	# Set up self
	vertical = true
	name = str(get_parent().get_children().find(self)) + "-LayerGraph"
	add_theme_constant_override(&"separation", data.layer_spacing)
	SignalBus.reset_pressed.connect(
		func() -> void:
			data = schema
			_update_layers()
			#SignalBus.reset_complete.emit()
	)
	_update_layers()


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
	if data.series_pitches != _previous_series_pitches:
		_ticks_since_series_pitches_change = 0
		_previous_series_pitches = data.series_pitches
	else:
		_ticks_since_series_pitches_change += 1
	var points: float = data.budget
	var active_cells: Array[Cell] = []
	# Account for costs of already active Cells
	for layer: Layer in get_layers():
		if layer.active_cell: # Probably a more OO way to do this
			if layer.active_cell.pitch not in data.series_pitches:
				points -= calculate_cost(layer.active_cell, layer.data.register)
	# Update Layers
	for layer: Layer in get_layers():
		points = layer.process_input(points)
		active_cells.append(layer.active_cell)
	# Push state info for VFX update
	SignalBus.chain_updated.emit(self, active_cells)
	Debug.graph_update_finished.emit(self, data.budget, points)


func add_layer(layer: Layer) -> void:
	add_child(layer)
	move_child(layer, 0)


func remove_layer(layer: Layer) -> void:
	var schema_idx: int = data.layer_schemas.find(layer.schema)
	data.layer_schemas.remove_at(schema_idx)
	layer.queue_free()


## Determines the cost of a cell based on its Layer's register and this graph's current series.
func calculate_cost(cell: Cell, register: Constants.Register) -> float:
	var cost := 0.0
	if (
		cell.pitch not in data.series_pitches
		and cell.last_move < _ticks_since_series_pitches_change # Don't charge Cells that are out-of-series only because the series/tonic changed
	):
		cost += data.non_series_base_cost * data.register_cost_scalars[register]
	return cost


## Called from Main to get data of current Graph config.
func export_data() -> LayerGraphSchema:
	data.layer_schemas.clear()
	for layer: Layer in get_children():
		data.layer_schemas.append(layer.export_data())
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
		"series",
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
				printerr("Layer " + name + " set_data_property(): Property not found (" + property + ")")
				return
	SignalBus.automaton_data_changed.emit()


func _update_layers() -> void:
	for child: Node in get_children():
		child.free()

	# Set up layers
	for layer_schema: LayerSchema in data.layer_schemas:
		var new_layer := Layer.new()
		new_layer.schema = layer_schema
		add_child(new_layer)
		move_child(new_layer, 0)
	add_theme_constant_override(&"separation", data.layer_spacing)
