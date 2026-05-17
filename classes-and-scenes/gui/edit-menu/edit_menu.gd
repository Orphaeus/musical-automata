class_name EditMenu
extends PanelContainer
##

const _LAYER_GRAPH_MODE_OPTIONS: PackedScene = preload("uid://bw5stdmbecdbq")
const _LAYER_MODE_OPTIONS: PackedScene = preload("uid://fio53yodh7or")

var _current_options: VBoxContainer

@onready var _menu_title_label: RichTextLabel = %MenuTitleLabel
@onready var _options: MarginContainer = %Options


func _ready() -> void:
	visible = false
	SignalBus.create_graph_requested.connect(_on_create_graph_requested)
	SignalBus.create_layer_requested.connect(_on_create_layer_requested)
	SignalBus.edit_menu_requested.connect(_on_edit_menu_requested)


func _on_create_graph_requested() -> void:
	pass


func _on_create_layer_requested(parent: LayerGraph) -> void:
	var new_layer := Layer.new()
	parent.add_layer(new_layer)
	var new_options: LayerModeOptions = _LAYER_MODE_OPTIONS.instantiate()
	new_options.setting_changed.connect(
		func(property: String, new_value: Variant) -> void:
			new_layer.set_data(property, new_value)
	)
	_options.add_child(new_options)
	_current_options = new_options
	new_options.setup(new_layer)


func _on_edit_menu_requested(target: Control) -> void:
	if _current_options:
		_current_options.free()

	_menu_title_label.text = "Edit " + target.name

	if target is LayerGraph:
		var layer_graph := target as LayerGraph
		var new_options: LayerGraphModeOptions = _LAYER_GRAPH_MODE_OPTIONS.instantiate()
		new_options.setting_changed.connect(
			func(property: String, new_value: Variant) -> void:
				layer_graph.set_data(property, new_value)
		)
		_options.add_child(new_options)
		_current_options = new_options
		new_options.setup(layer_graph)
	elif target is Layer:
		var layer := target as Layer
		var new_options: LayerModeOptions = _LAYER_MODE_OPTIONS.instantiate()
		new_options.setting_changed.connect(
			func(property: String, new_value: Variant) -> void:
				layer.set_data(property, new_value)
		)
		_options.add_child(new_options)
		_current_options = new_options
		new_options.setup(layer)

	visible = true


func _on_close_button_pressed() -> void:
	visible = false
