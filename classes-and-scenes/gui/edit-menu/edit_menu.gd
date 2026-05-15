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

var _edit_target: Control

@onready var _menu_title_label: RichTextLabel = %MenuTitleLabel
@onready var _options: VBoxContainer = %Options


func _ready() -> void:
	visible = false
	SignalBus.edit_menu_requested.connect(_on_edit_menu_requested)


func _switch_mode(mode: Mode) -> void:
	for child: Control in _options.get_children():
		child.queue_free()

	_menu_title_label.text = "Edit " + _edit_target.name
	match mode:
		Mode.GRAPH:
			pass
		Mode.LAYER:
			var target: Layer = _edit_target

			# Register dropdown
			var new_dropdown_option: DropdownOption = _DROPDOWN_OPTION.instantiate()
			_options.add_child(new_dropdown_option)
			new_dropdown_option.label.text = "Register"
			for s: String in ["Soprano", "Alto", "Tenor", "Bass"]:
				new_dropdown_option.option_button.add_item(s)
			new_dropdown_option.item_selected.connect(
				func(item_text: String) -> void:
					target.data.register = Constants.Register.keys().find(item_text) as Constants.Register
			)

			# Ambitus specification
			var new_ambitus_option: AmbitusOption = _AMBITUS_OPTION.instantiate()
			_options.add_child(new_ambitus_option)
			new_ambitus_option.changed.connect(
				func(new_ambitus: Ambitus) -> void:
					target.data.ambitus = new_ambitus
			)

			# Active pitch dropdown
			new_dropdown_option = _DROPDOWN_OPTION.instantiate()
			_options.add_child(new_dropdown_option)
			new_dropdown_option.label.text = "Starting pitch"
			for pitch: Constants.SPNPitch in target.data.pitches:
				new_dropdown_option.option_button.add_item((Constants.SPNPitch.keys() as Array[String])[pitch as int])
			new_dropdown_option.item_selected.connect(
				func(item_text: String) -> void:
					target.data.active_cell_idx = target.data.pitches.find(Constants.SPNPitch[item_text])
			)

			# Initial duration dropdown

			# Oscillator dropdown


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
