class_name EditMenu
extends PanelContainer

enum Mode {
	GRAPH,
	LAYER,
}

const _GRAPH_MODE_OPTIONS: PackedScene = preload("uid://bw5stdmbecdbq")
const _LAYER_MODE_OPTIONS: PackedScene = preload("uid://fio53yodh7or")

var _current_options: VBoxContainer
var _edit_target: Control

@onready var _menu_title_label: RichTextLabel = %MenuTitleLabel
@onready var _options: MarginContainer = %Options


func _ready() -> void:
	visible = false
	SignalBus.edit_menu_requested.connect(_on_edit_menu_requested)


func _switch_mode(mode: Mode) -> void:
	if _current_options:
		_current_options.free()

	_menu_title_label.text = "Edit " + _edit_target.name

	match mode:
		Mode.GRAPH:
			if _edit_target is LayerGraph:
				var layer_graph := _edit_target as LayerGraph
				var new_options: GraphModeOptions = _GRAPH_MODE_OPTIONS.instantiate()
				# ...
				_options.add_child(new_options)
			else:
				var cell_graph := _edit_target as CellGraph
				# ...
		Mode.LAYER:
			var layer := _edit_target as Layer
			var new_options: LayerModeOptions = _LAYER_MODE_OPTIONS.instantiate()
			new_options.setting_changed.connect(
				func(property: String, new_value: Variant) -> void:
					layer.set_data(property, new_value)
			)
			_options.add_child(new_options)
			_options.move_child(new_options, 1)
			_current_options = new_options
			new_options.setup(layer)


func _on_close_button_pressed() -> void:
	visible = false


func _on_edit_menu_requested(target: Control) -> void:
	visible = true
	if target is Graph:
		_edit_target = target
		_switch_mode(Mode.GRAPH)
	if target is Layer:
		_edit_target = target
		_switch_mode(Mode.LAYER)
