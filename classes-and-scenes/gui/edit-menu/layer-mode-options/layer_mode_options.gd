class_name LayerModeOptions
extends VBoxContainer
## Mode for the EditMenu which specifically deals with editing a Layer.

signal setting_changed(setting: String, new_value: Variant)

var target: Layer

@onready var _ambitus_option: AmbitusOption = $AmbitusOption
@onready var _view_parent_button: Button = $ViewParentButton
@onready var _oscillator_dropdown: DropdownOption = $OscillatorDropdown
@onready var _register_dropdown: DropdownOption = $RegisterDropdown
@onready var _spacing_option: SliderOption = $SpacingOption
@onready var _starting_pitch_option: DropdownOption = $StartingPitchDropdown


func setup(layer: Layer) -> void:
	target = layer

	_ambitus_option.setup(layer)
	_ambitus_option.changed.connect(
		func(new_ambitus: Ambitus) -> void:
			setting_changed.emit("ambitus", new_ambitus)
	)
	_ambitus_option.change_failed_invalid.connect(
		func() -> void:
			pass # TODO
	)

	_oscillator_dropdown.option_button.select(layer.data.oscillator as int)
	_oscillator_dropdown.item_selected.connect(
		func(item_text: String) -> void:
			setting_changed.emit("oscillator", Oscillators.Oscillator[item_text.to_upper()])
	)

	_register_dropdown.option_button.select(layer.data.register as int)
	_register_dropdown.item_selected.connect(
		func(item_text: String) -> void:
			setting_changed.emit("register", Constants.Register[item_text.to_upper()])
	)

	_spacing_option.setup(layer.data.cell_spacing)
	_spacing_option.value_changed.connect(
		func(new_value: float) -> void:
			setting_changed.emit("cell_spacing", new_value)
	)

	var starting_pitch_list: Array[String]
	for pitch: Constants.SPNPitch in layer.data.pitches:
		var pitch_str: String = Constants.SPNPitch.find_key(pitch)
		_starting_pitch_option.option_button.add_item(pitch_str)
		starting_pitch_list.append(pitch_str)
	var selected: Constants.SPNPitch = layer.active_cell.pitch if layer.active_cell else layer.data.pitches[0]
	_starting_pitch_option.option_button.select(starting_pitch_list.find(Constants.SPNPitch.find_key(selected)))
	_starting_pitch_option.item_selected.connect(
		func(item_text: String) -> void:
			setting_changed.emit("starting_pitch", Constants.SPNPitch[item_text])
	)

	_view_parent_button.text = "View parent (" + target.get_parent().name + ")"


func refresh() -> void:
	setup(target)


func _on_back_button_pressed() -> void:
	SignalBus.edit_menu_requested.emit(target.get_parent())


func _on_delete_layer_button_pressed() -> void:
	(target.get_parent() as LayerGraph).remove_layer(target)
	# Go back to the LayerGraph edit menu since the Layer we're examining no longer exists
	SignalBus.edit_menu_requested.emit(target.get_parent())
