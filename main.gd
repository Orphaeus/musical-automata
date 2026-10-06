class_name Main
extends Node


@onready var _bloom_texture: TextureRect = %BloomTexture


func _ready() -> void:
	(_bloom_texture.material as ShaderMaterial).set_shader_parameter("inactive_color", Constants.INACTIVE_CELL_COLOR)
	print((_bloom_texture.material as ShaderMaterial).get_shader_parameter("inactive_color"))
	if Settings.use_debug:
		Debug.set_active.call_deferred(true, Debug.Flags.ALL)
