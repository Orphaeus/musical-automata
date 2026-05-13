extends Node
## Provides a Synthesizer, an Instrument (synth config), and an audio bus to be used to play audio.

var bus_name := ""
var instrument: Instrument
var synth: Synthesizer


func setup(p_bus_name: String) -> void:
	bus_name = p_bus_name
	if AudioServer.get_bus_index(bus_name) == -1:
		# No bus exists for this Instrument, must create one
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)


## Generates a frame of a waveform to be used in the rest of a Synthesizer's module chain.
class Oscillator:
	var _wave_type := ""


	func _init(wave_type: String) -> void:
		_wave_type = wave_type


	func generate(phase: float) -> Vector2:
		var frame := Vector2.ONE
		match _wave_type:
			"sine":
				frame *= sin(phase * TAU)
		return frame
