extends VBoxContainer

@onready var _value_label: Label = $HBoxContainer/ValueLabel


func _on_h_slider_value_changed(value: float) -> void:
	_value_label.text = str(value)
