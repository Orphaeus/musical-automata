class_name LayerModeOptions
extends VBoxContainer
## Mode for the EditMenu which specifically deals with editing a Layer.

signal register_changed(register: Constants.Register)
signal ambitus_changed(ambitus: Ambitus)
signal starting_pitch_changed(pitch: Constants.SPNPitch)
signal oscillator_changed(oscillator: Oscillators.Oscillator)

@onready var _register_dropdown: DropdownOption = $RegisterDropdown
@onready var _ambitus_option: AmbitusOption = $AmbitusOption
@onready var _starting_pitch_option_button: OptionButton = $StartingPitchDropdown/OptionButton
@onready var _oscillator_dropdown: DropdownOption = $OscillatorDropdown


func setup(layer: Layer) -> void:
	_register_dropdown.option_button.select(layer.data.register as int)
	_ambitus_option.setup(layer)
	var starting_pitch_list: Array[String]
	for pitch: Constants.SPNPitch in layer.data.pitches:
		var pitch_str: String = Constants.key_str_from_value(Constants.SPNPitch, pitch)
		_starting_pitch_option_button.add_item(pitch_str)
		starting_pitch_list.append(pitch_str)
	_starting_pitch_option_button.select(starting_pitch_list.find(Constants.key_str_from_value(Constants.SPNPitch, layer.active_cell.pitch)))
	_oscillator_dropdown.option_button.select(layer.data.oscillator as int)

func _on_register_dropdown_item_selected(item_text: String) -> void:
	register_changed.emit(Constants.Register[item_text.to_upper()])


func _on_ambitus_option_changed(new_ambitus: Ambitus) -> void:
	ambitus_changed.emit(new_ambitus)


func _on_starting_pitch_dropdown_item_selected(item_text: String) -> void:
	starting_pitch_changed.emit(Constants.SPNPitch[item_text.to_upper()])


func _on_oscillator_dropdown_item_selected(item_text: String) -> void:
	oscillator_changed.emit(Oscillators.Oscillator[item_text.to_upper()])
