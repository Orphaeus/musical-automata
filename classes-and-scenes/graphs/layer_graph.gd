class_name LayerGraph
extends Graph
## A Graph organized into Layers of Cells.

const _LAYER = preload("uid://cgqdvc3r5yjua")

var _ticks_since_series_change := 0

## Live copy of schema data, can be modified at runtime.
# Parent provides a generic GraphSchema; narrow its type for type-safety and autocomplete
@onready var data := schema as LayerGraphSchema
## Stores the previous series so we can choose to not charge layers for Cells that didn't change
## but are now outside the series.
@onready var _previous_series: Constants.Series = data.series


func _ready() -> void:
	# Set up self
	name = str(get_parent().get_children().find(self)) + "-LayerGraph"
	SignalBus.graph_setting_changed.connect(_update_setting)
	add_theme_constant_override(&"separation", data.layer_spacing)

	# Set up new layers
	for i: int in range(data.layer_schemas.size()):
		var new_layer: Layer = _LAYER.instantiate()
		new_layer.schema = data.layer_schemas[i]
		new_layer.position = position - Vector2(0, data.layer_spacing * i)
		add_child(new_layer)
		move_child(new_layer, 0)
		i += 1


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
	else:
		_ticks_since_series_change += 1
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


## Determines the cost of a cell based on its Layer's register and this graph's current series.
func calculate_cost(cell: Cell, register: Constants.Register) -> float:
	var cost := 0.0
	if (
		cell.pitch not in data.series_pitches
		and cell.last_move < _ticks_since_series_change # Don't charge Cells that are out-of-series only because the series changed
	):
		cost += data.non_series_base_cost * data.register_cost_scalars[register]
	return cost


## Called from Main to get data of current Graph config.
func export_config() -> LayerGraphSchema:
	data.layer_schemas.clear()
	for layer: Layer in get_children():
		data.layer_schemas.append(layer.data)
	print(data.layer_schemas)
	return data


## Returns this LayerGraph's Layers in the order that they are defined in the LayerGraphSchema. Due
## to the strict ordering enforced by VBoxContainer, this is NOT tree order.
func get_layers() -> Array[Layer]:
	var layers: Array[Layer]
	layers.assign(get_children())
	layers.reverse()
	return layers


func reset() -> void:
	data = schema
	# TODO: Need to actually update children


func _update_setting(setting_name: StringName, new_value: float) -> void:
	set(setting_name.to_lower().to_snake_case(), new_value)
