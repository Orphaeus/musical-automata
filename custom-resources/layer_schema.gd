class_name LayerSchema
extends Resource
## Contains data about a single Layer. Passed from a LayerGraph to one of its Layers.

## How far apart the Layer's Cells are on the screen (in pixels).
@export var cell_spacing := 25
## The type of oscillator this Layer's Cells should use to play audio.
@export var oscillator := Oscillators.Oscillator.SINE
## List of pitches assigned to the Layer's Cells.
@export var pitches: Array[Constants.SPNPitch] = []
## Generalization about the relative location of the Layer in pitch space.
@export var register := Constants.Register.BASS
## Which of this Layer's Cells will be activated at load time.
@export var starting_pitch := Constants.SPNPitch.A0

## Editor helper only. Immediately sets pitches at load time if given a value (setter is called when
## the automaton is loaded).
@export var ambitus: Ambitus:
	set(new_value):
		if not new_value:
			return # Empty at load if loading user-created automaton
		pitches.clear()
		for pitch: int in range(new_value.start, new_value.end + 1):
			pitches.append(pitch as Constants.SPNPitch)
