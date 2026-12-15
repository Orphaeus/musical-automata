class_name GUI
extends Control
## Does the clicky and tappy stuff

@onready var _debug_console: DebugConsole = %DebugConsole
@onready var _edit_menu: EditMenu = %EditMenu
@onready var _save_load_dialog: SaveLoadDialog = $SaveLoadDialog
@onready var _state_label: Label = %StateLabel


func _ready() -> void:
	update_label_text("stopped")
	SignalBus.running_toggled.connect(
		func(running: bool) -> void:
			var new_text: String = "Running" if running else "stopped"
			update_label_text(new_text)
	)
	SignalBus.load_completed.connect(
		func() -> void:
			_edit_menu.close()
	)


func add_log_message(message: String) -> void:
	_debug_console.append_message(message)


func update_label_text(new_text: String) -> void:
	_state_label.text = new_text


func _on_clear_button_pressed() -> void:
	SignalBus.clear_pressed.emit()


func _on_save_button_pressed() -> void:
	_save_load_dialog.file_mode = FileDialog.FileMode.FILE_MODE_SAVE_FILE
	_save_load_dialog.popup()


func _on_start_stop_button_pressed() -> void:
	SignalBus.start_stop_pressed.emit()


func _on_reset_button_pressed() -> void:
	SignalBus.clear_pressed.emit()
	SignalBus.reset_pressed.emit()


func _on_load_button_pressed() -> void:
	_save_load_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_save_load_dialog.popup()


func _on_toggle_debug_button_pressed() -> void:
	Settings.use_debug = !Settings.use_debug
	_debug_console.visible = Settings.use_debug


func _on_save_load_dialog_save_confirmed(filename: String) -> void:
	SignalBus.save_requested.emit(filename)


func _on_save_load_dialog_load_confirmed(filename: String) -> void:
	SignalBus.load_requested.emit(filename)
