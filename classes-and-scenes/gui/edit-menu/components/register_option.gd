class_name RegisterOption
extends VBoxContainer

signal value_changed(register: Constants.Register, new_value: float)

## Maximum number of characters that may be displayed by the value labels. Label width is locked
## to accommodate this amount.
@export var max_chars := 4

@onready var _alto_slider: HSlider = $HBoxContainer5/SliderContainer/HBoxContainer2/AltoSlider
@onready var _alto_value_label: Label = $HBoxContainer5/SliderContainer/HBoxContainer2/AltoValueLabel
@onready var _bass_slider: HSlider = $HBoxContainer5/SliderContainer/HBoxContainer4/BassSlider
@onready var _bass_value_label: Label = $HBoxContainer5/SliderContainer/HBoxContainer4/BassValueLabel
@onready var _soprano_slider: HSlider = $HBoxContainer5/SliderContainer/HBoxContainer/SopranoSlider
@onready var _soprano_value_label: Label = $HBoxContainer5/SliderContainer/HBoxContainer/SopranoValueLabel
@onready var _tenor_slider: HSlider = $HBoxContainer5/SliderContainer/HBoxContainer3/TenorSlider
@onready var _tenor_value_label: Label = $HBoxContainer5/SliderContainer/HBoxContainer3/TenorValueLabel


func setup(values: Dictionary[Constants.Register, float]) -> void:
	_alto_slider.value = values[Constants.Register.ALTO]
	_bass_slider.value = values[Constants.Register.BASS]
	_soprano_slider.value = values[Constants.Register.SOPRANO]
	_tenor_slider.value = values[Constants.Register.TENOR]


func _on_soprano_slider_value_changed(value: float) -> void:
	_soprano_value_label.text = "%*.*f" % [max_chars, 2, value]
	value_changed.emit(Constants.Register.SOPRANO, value)


func _on_alto_slider_value_changed(value: float) -> void:
	_alto_value_label.text = "%*.*f" % [max_chars, 2, value]
	value_changed.emit(Constants.Register.ALTO, value)


func _on_tenor_slider_value_changed(value: float) -> void:
	_tenor_value_label.text = "%*.*f" % [max_chars, 2, value]
	value_changed.emit(Constants.Register.TENOR, value)


func _on_bass_slider_value_changed(value: float) -> void:
	_bass_value_label.text = "%*.*f" % [max_chars, 2, value]
	value_changed.emit(Constants.Register.BASS, value)
