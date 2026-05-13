class_name Cell
extends Node2D
## A single Cell on the graph. Has a state and an audio player.

signal clicked(me: Cell)

const NOTE_FILENAMES: Dictionary[String, String] = {
	"A": "a",
	"A#": "a_sharp",
	"Bb": "b_flat",
	"B": "b",
	"C": "c",
	"C#": "c_sharp",
	"Db": "d_flat",
	"D": "d",
	"D#": "d_sharp",
	"Eb": "e_flat",
	"E": "e",
	"F": "f",
	"F#": "f_sharp",
	"Gb": "g_flat",
	"G": "g",
	"G#": "g_sharp",
	"Ab": "a_flat",
}
const NOTE_FILENAME_DARK_SUFFIX := "_dark"

var active_color := Color()
## Number of ticks since this Cell moved. Set by parent Layer, used by parent Graph to determine cost.
var last_move := 0
var pitch := Constants.SPNPitch.A0


var _color_tween: Tween
var _inactive_color := Color(0.035, 0.035, 0.035, 1.0)
var _state := false

@onready var marker_top: Marker2D = $Marker2DTop
@onready var marker_bottom: Marker2D = $Marker2DBottom

@onready var _background: Sprite2D = $Background
@onready var _cell_audio_player: CellAudioPlayer = $CellAudioPlayer
@onready var _note_name_sprite: Sprite2D = $NoteNameSprite


func _ready() -> void:
	# Will not work for Cells in non-Layer Graphs
	#name = "{}-{}".format([(get_parent() as Layer).pitches.find(pitch), Constants.SPNPitch.keys()[pitch]], "{}")
	name = str(pitch as int)
	@warning_ignore("integer_division")
	active_color = Constants.OCTAVE_COLORS[pitch / 12]
	modulate = _inactive_color

	var notes_list: Array[String] = Constants.NOTES_FLATS if Settings.prefer_flats else Constants.NOTES_SHARPS
	var note_texture_path := Config.CELL_TEXTURES_DIR + NOTE_FILENAMES[notes_list[pitch % 12]]
	if Settings.use_dark_labels:
		note_texture_path += NOTE_FILENAME_DARK_SUFFIX
		_background.texture = load(Config.CELL_TEXTURES_DIR + "node_bg_dark.png")
	_note_name_sprite.texture = load(note_texture_path + ".png")
	if Settings.hide_note_names:
		_note_name_sprite.hide()

	_cell_audio_player.pitch_freq = Constants.PITCH_FREQS[pitch]

	SignalBus.clear_pressed.connect(func() -> void: set_state(false))


func get_state() -> bool:
	return _state


func set_audio_bus(bus_name: String) -> void:
	_cell_audio_player.bus = bus_name


func set_oscillator(oscillator: Callable) -> void:
	_cell_audio_player.oscillator = oscillator


func set_state(new_value: bool) -> void:
	_state = new_value
	match _state:
		false:
			_cell_audio_player.playing = false
			_color_tween = create_tween()
			var fade_duration: float = Settings.tempo / 60.0 #/ 4 # Length of one sixteenth note
			_color_tween.tween_property(self, ^"modulate", _inactive_color, fade_duration)
		true:
			if _color_tween:
				_color_tween.kill()
			modulate = active_color
			_cell_audio_player.start_playing_grab_playback()


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if (
			(event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
			and event.is_pressed()
		):
			set_state(false if _state else true)
			clicked.emit(self)
