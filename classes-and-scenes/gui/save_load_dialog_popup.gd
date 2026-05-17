class_name SaveLoadDialog
extends FileDialog
## GUI element that allows saving and loading of automata.

signal load_confirmed(filename: String)
signal save_confirmed(filename: String, path: String)


func _on_about_to_popup() -> void:
	match file_mode:
		FileMode.FILE_MODE_OPEN_FILE:
			access = FileDialog.ACCESS_USERDATA
			root_subfolder = "automata"
			ok_button_text = "Load"
			title = "Load Automaton"
		FileMode.FILE_MODE_SAVE_FILE:
			access = FileDialog.ACCESS_USERDATA
			root_subfolder = "automata"
			ok_button_text = "Save"
			title = "Save Automaton"


func _on_confirmed() -> void:
	match file_mode:
		FileMode.FILE_MODE_OPEN_FILE:
			load_confirmed.emit(get_line_edit().text.trim_suffix(".tres"))
		FileMode.FILE_MODE_SAVE_FILE:
			save_confirmed.emit(get_line_edit().text.trim_suffix(".tres"))
	hide()
