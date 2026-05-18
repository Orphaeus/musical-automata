class_name Main
extends Node


@onready var _automaton: Automaton = %Automaton


func _ready() -> void:
	if Settings.use_debug:
		Debug.set_active.call_deferred(true, Debug.Flags.ALL)
