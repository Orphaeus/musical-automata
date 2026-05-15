class_name EditMenu
extends PanelContainer

enum Mode {
	GRAPH,
	LAYER,
}

const _GRAPH_MODE_OPTIONS = preload("uid://bw5stdmbecdbq")
const _LAYER_MODE_OPTIONS = preload("uid://fio53yodh7or")

var _current_options: VBoxContainer
var _edit_target: Control

@onready var _menu_title_label: RichTextLabel = %MenuTitleLabel
@onready var _content: VBoxContainer = %Content


func _ready() -> void:
	visible = false
	SignalBus.edit_menu_requested.connect(_on_edit_menu_requested)


func _switch_mode(mode: Mode) -> void:
	if _current_options:
		_current_options.free()

	_menu_title_label.text = "Edit " + _edit_target.name
	match mode:
		Mode.GRAPH:
			pass
		Mode.LAYER:
			var layer := _edit_target as Layer
			var new_options: LayerModeOptions = _LAYER_MODE_OPTIONS.instantiate()
			new_options.register_changed.connect(
				func(new_register: Constants.Register) -> void:
					layer.data.register = new_register
			)
			new_options.ambitus_changed.connect(
				func(new_ambitus: Ambitus) -> void:
					layer.data.ambitus = new_ambitus
			)
			new_options.starting_pitch_changed.connect(
				func(new_pitch: Constants.SPNPitch) -> void:
					layer.data.active_cell_idx = layer.data.pitches.find(new_pitch)
			)
			new_options.oscillator_changed.connect(
				func(new_oscillator: Oscillators.Oscillator) -> void:
					layer.data.oscillator = new_oscillator
			)
			_content.add_child(new_options)
			_content.move_child(new_options, 1)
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
