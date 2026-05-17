class_name LayerModeOptions
extends VBoxContainer
## Mode for the EditMenu which specifically deals with editing a Layer.

signal setting_changed(setting: String, new_value: Variant)

var _layer: Layer

@onready var _ambitus_option: AmbitusOption = $AmbitusOption
@onready var _oscillator_dropdown: DropdownOption = $OscillatorDropdown
@onready var _register_dropdown: DropdownOption = $RegisterDropdown
@onready var _spacing_option: SliderOption = $SpacingOption
@onready var _starting_pitch_option_button: OptionButton = $StartingPitchDropdown/OptionButton


func setup(layer: Layer) -> void:
	_layer = layer

	_ambitus_option.setup(layer)

	_oscillator_dropdown.option_button.select(layer.data.oscillator as int)

	_register_dropdown.option_button.select(layer.data.register as int)

	_spacing_option.setup(layer.data.cell_spacing)

	var starting_pitch_list: Array[String]
	for pitch: Constants.SPNPitch in layer.data.pitches:
		var pitch_str: String = Constants.SPNPitch.find_key(pitch)
		_starting_pitch_option_button.add_item(pitch_str)
		starting_pitch_list.append(pitch_str)
	var selected: Constants.SPNPitch = layer.active_cell.pitch if layer.active_cell else layer.data.pitches[0]
	_starting_pitch_option_button.select(starting_pitch_list.find(Constants.SPNPitch.find_key(selected)))


func _on_ambitus_option_changed(new_ambitus: Ambitus) -> void:
	setting_changed.emit("ambitus", new_ambitus)


func _on_delete_layer_button_pressed() -> void:
	(_layer.get_parent() as LayerGraph).remove_layer(_layer)


func _on_oscillator_dropdown_item_selected(item_text: String) -> void:
	setting_changed.emit("oscillator", Oscillators.Oscillator[item_text.to_upper()])


func _on_register_dropdown_item_selected(item_text: String) -> void:
	setting_changed.emit("register", Constants.Register[item_text.to_upper()])


func _on_spacing_option_value_changed(new_value: float) -> void:
	setting_changed.emit("cell_spacing", new_value)


func _on_starting_pitch_dropdown_item_selected(item_text: String) -> void:
	setting_changed.emit("starting_pitch", Constants.SPNPitch[item_text])
