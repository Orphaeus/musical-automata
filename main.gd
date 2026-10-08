class_name Main
extends Node

@onready var automaton_viewport: SubViewport = %AutomatonViewport
@onready var glow_sub_viewport: SubViewport = %GlowSubViewport


func _ready() -> void:
	if Settings.use_debug:
		Debug.set_active.call_deferred(true, Debug.Flags.ALL)
	# Share AutomatonViewport's World2d with GlowSubViewport
	glow_sub_viewport.set_world_2d.call_deferred(automaton_viewport.get_world_2d())
