extends Node
## Autoload containing user-modifiable application settings.

signal prefer_flats_changed()

@export var use_debug := false:
	set(new_value):
		use_debug = new_value
		Debug.set_active(new_value, Debug.Flags.ALL)
@export var hide_note_names := false
@export var prefer_flats := true:
	set(new_value):
		prefer_flats = new_value
		prefer_flats_changed.emit()
## Update rate in beats per minute
@export var tempo := 60
@export var use_dark_labels := true
@export var use_empty_cells := true
