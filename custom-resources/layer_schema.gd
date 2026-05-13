class_name LayerSchema
extends Resource
## Contains data about a single Layer. Passed from a LayerGraph to one of its Layers.

## How far apart the Layer's Cells are on the screen (in pixels).
@export var cell_spacing := 64.0
## Which of this Layer's Cells will be activated at load time.
@export var active_cell_idx := 0
## The rhythm this layer will play first.
@export var initial_duration := Constants.Duration.QUARTER
## The type of oscillator this Layer's Cells should use to play audio.
@export var oscillator := Oscillators.Oscillator.SINE
## Generalization about the relative location of the Layer in pitch space.
@export var register := Constants.Register.BASS
## List of pitches assigned to the Layer's Cells.
@export var pitches: Array[Constants.SPNPitch] = []


## Editor helper only. Immediately sets pitches at load time if given a value (setter is called when
## the automaton is loaded).
@export var ambitus: Ambitus:
	set(new_value):
		for pitch: int in range(new_value.start, new_value.end + 1):
			pitches.append(pitch as Constants.SPNPitch)
