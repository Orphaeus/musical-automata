class_name Cell
extends TextureButton
## A single Cell on the graph. Has a state, GUI elements, and an audio player.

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
const NOTE_FILENAME_EMPTY_SUFFIX := "_empty"

var active_color := Color()
## Number of ticks since this Cell moved. Set by parent Layer, used by parent Graph to determine cost.
var last_move := 0
var pitch := Constants.SPNPitch.A0

var _color_tween: Tween
var _inactive_color := Color(0.094, 0.094, 0.094, 1.0)
var _max_activation_color := Color()
var _state := false

@onready var marker_top: Marker2D = $Marker2DTop
@onready var marker_bottom: Marker2D = $Marker2DBottom

@onready var _cell_audio_player: CellAudioPlayer = $CellAudioPlayer
@onready var _pitch_class_texture: TextureRect = $PitchClassTexture


func _ready() -> void:
	# Will not work for Cells in non-Layer Graphs
	#name = "{}-{}".format([(get_parent() as Layer).pitches.find(pitch), Constants.SPNPitch.keys()[pitch]], "{}")
	name = str(pitch as int)
	@warning_ignore("integer_division")
	_max_activation_color = Constants.OCTAVE_COLORS[pitch / 12]
	modulate = _inactive_color

	var notes_list: Array[String] = Constants.NOTES_FLATS if Settings.prefer_flats else Constants.NOTES_SHARPS
	var note_texture_path := Config.CELL_TEXTURES_DIR + NOTE_FILENAMES[notes_list[pitch % 12]]
	var bg_texture_path := Config.CELL_TEXTURES_DIR + "node_bg"
	if Settings.use_dark_labels:
		note_texture_path += NOTE_FILENAME_DARK_SUFFIX
		bg_texture_path += NOTE_FILENAME_DARK_SUFFIX
	if Settings.use_empty_cells:
		bg_texture_path += NOTE_FILENAME_EMPTY_SUFFIX
	texture_normal = load(bg_texture_path + ".png")
	_pitch_class_texture.texture = load(note_texture_path + ".png")
	if Settings.hide_note_names:
		_pitch_class_texture.hide()

	_cell_audio_player.pitch_freq = Constants.PITCH_FREQS[pitch]

	SignalBus.clear_pressed.connect(func() -> void: button_pressed = false)

	marker_top.position = Vector2(size.x / 2, 0)
	marker_bottom.position = Vector2(size.x / 2, size.y)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if (
			(event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT
			and event.is_pressed()
		):
			pass # TODO: Add right-click menu


func get_state() -> bool:
	return _state


func set_audio_bus(bus_name: String) -> void:
	_cell_audio_player.bus = bus_name


func set_oscillator(oscillator: Callable) -> void:
	_cell_audio_player.oscillator = oscillator


func set_volume(new_value: float) -> void:
	_cell_audio_player.volume_db = new_value


## Sets both this button and its texture child's visiblity layer to enable granular glow effects.
## new_value should only ever be 1 (Base) or 2 (Glow).
func _set_visibility_layer(new_value: int) -> void:
	visibility_layer = new_value
	_pitch_class_texture.visibility_layer = new_value


func _on_toggled(toggled_on: bool) -> void:
	match toggled_on:
		false:
			_cell_audio_player.playing = false
			_color_tween = create_tween()
			var fade_duration: float = Settings.tempo / 60.0 #/ 4 # Length of one sixteenth note
			_color_tween.tween_property(self, ^"modulate", _inactive_color, fade_duration)
			_set_visibility_layer(1)
		true:
			if _color_tween:
				_color_tween.kill()
			# DISABLED IN WEB BUILD: Get activation strength for color intensity
			#var db_above_min: float = _cell_audio_player.volume_db - Constants.MIN_VOLUME
			#db_above_min = db_above_min if db_above_min > 0 else 0.5 # Divide by 0 guard
			#var activation_strength: float = db_above_min / (Constants.MAX_VOLUME - Constants.MIN_VOLUME)
			active_color = _max_activation_color #lerp(_inactive_color, _max_activation_color, activation_strength)
			modulate = active_color
			_set_visibility_layer(2)

			_cell_audio_player.start_playing_grab_playback()
