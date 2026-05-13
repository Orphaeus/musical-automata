extends RefCounted
## Represents a chain of synthesis modules which can take a source signal as input and return it
## transformed as output.

var _modules: Array[SynthModules.Module] = []
var _oscillator: Oscillator


## Patches a module into the Synthesizer's chain.
func add_module(module: SynthModules.Module) -> void:
	_modules.append(module)


## Assigns a configured Oscillator to begin the module chain.
func set_oscillator(oscillator: Oscillator) -> void:
	_oscillator = oscillator


## Returns a single frame of audio data after transforming a source signal with the currently
## configured modules.
# Don't need to know frequency of wave, only phase matters since we are sampling a unit wave
# (see CellAudioPlayer._fill_buffer() note).
func get_frame(phase: float) -> Vector2:
	var frame: Vector2 = _oscillator.generate(phase)

	for module: SynthModules.Module in _modules:
		pass

	return frame
