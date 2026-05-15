extends Node
## Autoload that stores general application settings that may be modified at runtime.

@export var use_debug := true:
	set(new_value):
		use_debug = new_value
		Debug.set_active(new_value, Debug.Flags.ALL)
@export var hide_note_names := false
@export var prefer_flats := true
## Update rate in beats per minute
@export var tempo := 60
@export var use_dark_labels := true
