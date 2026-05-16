class_name GUI
extends Control
## Does the clicky and tappy stuff

signal start_stop_toggled()

@onready var _save_dialog: FileDialog = $SaveDialog
@onready var _state_label: Label = %StateLabel


func _ready() -> void:
	update_label_text("stopped")


func update_label_text(new_text: String) -> void:
	_state_label.text = new_text


func _on_clear_button_pressed() -> void:
	SignalBus.clear_pressed.emit()


func _on_save_button_pressed() -> void:
	_save_dialog.popup()


func _on_save_dialog_popup_save_confirmed(filename: String) -> void:
	SignalBus.save_requested.emit(filename, Config.SAVE_PATH_DEV)


func _on_start_stop_button_pressed() -> void:
	start_stop_toggled.emit()


func _on_reset_button_pressed() -> void:
	pass # Replace with function body.


func _on_load_button_pressed() -> void:
	pass # Replace with function body.
