class_name Oscillators
## List of oscillator functions available for producing audio.

enum Oscillator {
	SAW,
	SINE,
	SQUARE,
	TRIANGLE,
}


static func get_oscillator(oscillator: Oscillator) -> Callable:
	match oscillator:
		Oscillator.SAW:
			return saw
		Oscillator.SINE:
			return sine
		Oscillator.SQUARE:
			return square
		Oscillator.TRIANGLE:
			return triangle
		_: # Make the parser happy
			return Callable()


static func saw(phase: float) -> float:
	return fmod((phase * TAU / PI) - 1, 2) - 1


static func sine(phase: float) -> float:
	return sin(phase * TAU)


static func square(phase: float) -> float:
	return sign(sin(phase * TAU))


static func triangle(phase: float) -> float:
	return asin(sin(phase * TAU)) * 4 / TAU
