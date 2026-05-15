class_name EditMenu
extends PanelContainer

enum Mode {
	GRAPH,
	LAYER,
}

const _AMBITUS_OPTION = preload("uid://8vqkk4xqbcyl")
const _DROPDOWN_OPTION = preload("uid://d18dnxxjoeb7a")
const _LAYER_LIST_CONTAINER = preload("uid://ce61yy36fv3wn")
const _REGISTER_OPTION = preload("uid://c17lwk3d8y60c")
const _SECTION_TITLE_CONTAINER = preload("uid://blcs7lmfwtfry")
const _SLIDER_OPTION = preload("uid://xlslh8oqkyy2")
const _TOGGLE_OPTION = preload("uid://c37hp71cpx4ie")

var _current_options: VBoxContainer
var _edit_target: Control

@onready var _menu_title_label: RichTextLabel = %MenuTitleLabel
@onready var _content: VBoxContainer = %Content


func _ready() -> void:
	visible = false
	SignalBus.edit_menu_requested.connect(_on_edit_menu_requested)


func _switch_mode(mode: Mode) -> void:
	for child: Control in _current_options.get_children():
		child.queue_free()

	_menu_title_label.text = "Edit " + _edit_target.name
	match mode:
		Mode.GRAPH:
			pass
		Mode.LAYER:
			pass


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
