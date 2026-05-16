extends VBoxContainer

signal value_changed(register: Constants.Register, new_value: float)

@onready var _soprano_value_label: Label = $HBoxContainer5/SliderContainer/HBoxContainer/SopranoValueLabel
@onready var _alto_value_label: Label = $HBoxContainer5/SliderContainer/HBoxContainer2/AltoValueLabel
@onready var _tenor_value_label: Label = $HBoxContainer5/SliderContainer/HBoxContainer3/TenorValueLabel
@onready var _bass_value_label: Label = $HBoxContainer5/SliderContainer/HBoxContainer4/BassValueLabel


func _on_soprano_slider_value_changed(value: float) -> void:
	_soprano_value_label.text = str(value)
	value_changed.emit(Constants.Register.SOPRANO, value)


func _on_alto_slider_value_changed(value: float) -> void:
	_alto_value_label.text = str(value)
	value_changed.emit(Constants.Register.ALTO, value)


func _on_tenor_slider_value_changed(value: float) -> void:
	_tenor_value_label.text = str(value)
	value_changed.emit(Constants.Register.TENOR, value)


func _on_bass_slider_value_changed(value: float) -> void:
	_bass_value_label.text = str(value)
	value_changed.emit(Constants.Register.BASS, value)
