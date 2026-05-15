class_name GUI
extends Control
## Does the clicky and tappy stuff

signal start_stop_toggled()

@onready var _edit_menu: PanelContainer = %EditMenu
@onready var _save_dialog: FileDialog = $SaveDialog
@onready var _state_label: Label = %StateLabel


func _ready() -> void:
	update_label_text("stopped")
	for slider: HSlider in get_tree().get_nodes_in_group("sliders"):
		slider.value_changed.connect(_on_right_menu_value_changed.bind(slider))
		slider.value_changed.emit(slider.value)


func update_label_text(new_text: String) -> void:
	_state_label.text = new_text


func _on_clear_button_pressed() -> void:
	SignalBus.clear_pressed.emit()


func _on_right_menu_value_changed(new_value: float, slider: HSlider) -> void:
	var value_label: Label = slider.get_node("../ValueLabel")
	var new_value_decimals: float = fmod(new_value, 1.0)
	var round_places := 0
	if new_value_decimals > 0.0:
		round_places = str(new_value_decimals).get_slice(".", 1).length()
	value_label.text = "%6.*f" % [round_places, new_value]
	var setting_label: Label = slider.get_node("../../SettingNameLabel")
	SignalBus.graph_setting_changed.emit(setting_label.text, new_value)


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
