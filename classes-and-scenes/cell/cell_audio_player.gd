class_name CellAudioPlayer
extends AudioStreamPlayer
## Handles playback and generation of audio for a Cell.

const _FADE_IN_LENGTH := 200

var oscillator: Callable
var pitch_freq := 440.0

var _fade_frames_remaining := 0
var _fade_scalar := 0.0
var _phase := 0.0
var _playback: AudioStreamGeneratorPlayback
var _sample_rate: float = AudioServer.get_mix_rate()


func _process(_delta: float) -> void:
	if playing:
		_fill_buffer()


func start_playing_grab_playback() -> void:
	playing = true
	_playback = get_stream_playback()
	_fade_frames_remaining = _FADE_IN_LENGTH
	_fade_scalar = 0.0


func _fill_buffer() -> void:
	# Every sample advances along the wave by increment. _phase is current position within a
	# single cycle of the wave. We are not sampling (e.g.) a 440Hz wave at 44.1kHz, we are
	# sampling a "unit" wave at an interval such that 44100 samples cover 440 cycles of the wave.
	# OR
	# We are sampling a single cycle of a unit wave 44100 times per second, at an interval such that
	# we cover the whole cycle 440 times in one second.
	# AND
	# We have a single cycle of a unit wave. How far do we increment the location of each sample
	# if we want to cover the whole cycle 440 times after taking 44100 samples?
	# Answer: There must be 1/440 * 44100 (100.22727) samples per cycle, so each sample is
	# 1/100.22727 of a cycle. Thus, our increment per sample is 1/100.22727; 1/100.22727 * 44100 = 440.
	# OR
	# How far apart must samples be so that it takes 44100/440 (100.22727) samples to cover one
	# cycle of a unit wave?
	var increment: float = pitch_freq / _sample_rate
	var frames_available: int = _playback.get_frames_available()
	while frames_available > 0:
		var amplitude: float = oscillator.call(_phase)
		_playback.push_frame(Vector2(amplitude, amplitude) * _fade_scalar) # Stereo with a fade-in
		_phase = fmod(_phase + increment, 1.0)
		if _fade_frames_remaining > 0:
			_fade_scalar += 1.0 / _FADE_IN_LENGTH
			_fade_frames_remaining -= 1
		frames_available -= 1
