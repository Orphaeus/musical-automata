class_name AmbitusOption
extends VBoxContainer

signal changed(new_ambitus: Ambitus)

var _start_pitch_class := ""
var _start_octave := ""
var _end_pitch_class := ""
var _end_octave := ""

@onready var _start_pitch_class_button: OptionButton = $MenusContainer/StartPitchClassButton
@onready var _start_octave_button: OptionButton = $MenusContainer/StartOctaveButton
@onready var _end_pitch_class_button: OptionButton = $MenusContainer/EndPitchClassButton
@onready var _end_octave_button: OptionButton = $MenusContainer/EndOctaveButton


func _on_apply_button_pressed() -> void:
	if (
		_start_octave == "8" and _start_pitch_class != "C"
		or _end_octave == "8" and _end_pitch_class != "C"
		or _start_octave == "0" and _start_pitch_class not in ["A", "Bb", "B"]
		or _end_octave == "0" and _end_pitch_class not in ["A", "Bb", "B"]
	):
		return # TODO: Show error
	var start := Constants.SPNPitch.keys().find(_start_pitch_class + _start_octave) as Constants.SPNPitch
	var end := Constants.SPNPitch.keys().find(_end_pitch_class + _end_octave) as Constants.SPNPitch
	changed.emit(Ambitus.new(start, end))


func _on_start_pitch_class_button_item_selected(index: int) -> void:
	_start_pitch_class = _start_pitch_class_button.get_item_text(index)


func _on_start_octave_button_item_selected(index: int) -> void:
	_start_octave = _start_octave_button.get_item_text(index)


func _on_end_pitch_class_button_item_selected(index: int) -> void:
	_end_pitch_class = _end_pitch_class_button.get_item_text(index)


func _on_end_octave_button_item_selected(index: int) -> void:
	_end_octave = _end_octave_button.get_item_text(index)
