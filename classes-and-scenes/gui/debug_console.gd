class_name DebugConsole
extends PanelContainer


@onready var _rich_text_label: RichTextLabel = $RichTextLabel


func _ready() -> void:
	_rich_text_label.text = ""


func append_message(message: String) -> void:
	_rich_text_label.text += "[code]" + message
