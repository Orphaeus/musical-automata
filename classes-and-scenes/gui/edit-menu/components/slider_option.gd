class_name SliderOption
extends VBoxContainer

signal value_changed(new_value: float)

@onready var _slider: HSlider = $HSlider
@onready var _value_label: Label = $HBoxContainer/ValueLabel


func setup(value: float) -> void:
	_slider.value = value


func _on_h_slider_value_changed(value: float) -> void:
	_value_label.text = str(value)
	value_changed.emit(value)
