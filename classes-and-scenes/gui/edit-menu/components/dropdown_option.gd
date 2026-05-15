class_name DropdownOption
extends HBoxContainer

signal item_selected(item_text: String)

@onready var label: Label = $Label
@onready var option_button: OptionButton = $OptionButton


func _on_option_button_item_selected(index: int) -> void:
	item_selected.emit(option_button.get_item_text(index))
