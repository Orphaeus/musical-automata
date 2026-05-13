extends FileDialog

signal save_confirmed(filename: String)


func _on_confirmed() -> void:
	save_confirmed.emit(get_line_edit().text.trim_suffix(".tres"))
	hide()
