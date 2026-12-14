class_name AmbitusOption
extends VBoxContainer
##

signal changed(new_ambitus: Ambitus)
signal change_failed_invalid()

var _pitch_class_list: Array[String]
var _start_pitch_class := ""
var _start_octave := ""
var _end_pitch_class := ""
var _end_octave := ""

@onready var _start_pitch_class_button: OptionButton = $MenusContainer/StartPitchClassButton
@onready var _start_octave_button: OptionButton = $MenusContainer/StartOctaveButton
@onready var _end_pitch_class_button: OptionButton = $MenusContainer/EndPitchClassButton
@onready var _end_octave_button: OptionButton = $MenusContainer/EndOctaveButton


func setup(layer: Layer) -> void:
	# Set up _pitch_class_list
	_pitch_class_list = Constants.NOTES_FLATS if Settings.prefer_flats else Constants.NOTES_SHARPS
	Settings.prefer_flats_changed.connect(
		func() -> void:
			_pitch_class_list = Constants.NOTES_FLATS if Settings.prefer_flats else Constants.NOTES_SHARPS
	)
	for pitch_class: String in _pitch_class_list:
		_start_pitch_class_button.add_item(pitch_class)
		_end_pitch_class_button.add_item(pitch_class)

	# Set up buttons
	var start: String = Constants.SPNPitch.keys()[layer.data.pitches[0] as int]
	var start_split: PackedStringArray = start.rsplit("", true, 1)
	_start_pitch_class_button.select(_pitch_class_list.find(start_split[0]))
	_start_pitch_class = _start_pitch_class_button.get_item_text(_start_pitch_class_button.selected)
	_start_octave_button.select(int(start_split[1]))
	_start_octave = _start_octave_button.get_item_text(_start_octave_button.selected)
	var end: String = Constants.SPNPitch.keys()[layer.data.pitches[-1] as int]
	var end_split: PackedStringArray = end.rsplit("", true, 1)
	_end_pitch_class_button.select(_pitch_class_list.find(end_split[0]))
	_end_pitch_class = _end_pitch_class_button.get_item_text(_end_pitch_class_button.selected)
	_end_octave_button.select(int(end_split[1]))
	_end_octave = _end_octave_button.get_item_text(_end_octave_button.selected)


func _on_apply_button_pressed() -> void:
	if ( # TODO: Move this to ambitus.gd to keep all validity checks in one place?
		_start_octave == "8" and _start_pitch_class != "C"
		or _end_octave == "8" and _end_pitch_class != "C"
		or _start_octave == "0" and _start_pitch_class not in ["A", "Bb", "B"]
		or _end_octave == "0" and _end_pitch_class not in ["A", "Bb", "B"]
	):
		printerr("Cannot create Ambitus: Selected pitches are out of bounds")
	var start := Constants.SPNPitch.keys().find(_start_pitch_class + _start_octave) as Constants.SPNPitch
	var end := Constants.SPNPitch.keys().find(_end_pitch_class + _end_octave) as Constants.SPNPitch
	var new_ambitus := Ambitus.new(start, end)
	if new_ambitus.is_valid:
		changed.emit(Ambitus.new(start, end))
	else:
		change_failed_invalid.emit()


func _on_start_pitch_class_button_item_selected(index: int) -> void:
	_start_pitch_class = _start_pitch_class_button.get_item_text(index)


func _on_start_octave_button_item_selected(index: int) -> void:
	_start_octave = _start_octave_button.get_item_text(index)


func _on_end_pitch_class_button_item_selected(index: int) -> void:
	_end_pitch_class = _end_pitch_class_button.get_item_text(index)


func _on_end_octave_button_item_selected(index: int) -> void:
	_end_octave = _end_octave_button.get_item_text(index)
