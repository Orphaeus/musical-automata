class_name SliderOption
extends VBoxContainer

signal value_changed(new_value: float)

@onready var slider: HSlider = $HSlider
@onready var _value_label: Label = $HBoxContainer/ValueLabel


func _on_h_slider_value_changed(value: float) -> void:
	_value_label.text = str(value)
	value_changed.emit(value)
