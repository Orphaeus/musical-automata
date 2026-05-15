class_name LayerSchema
extends Resource
## Contains data about a single Layer. Passed from a LayerGraph to one of its Layers.
# TODO: Check which properties actually need to emit data_changed.

signal data_changed()

## How far apart the Layer's Cells are on the screen (in pixels).
@export var cell_spacing := 64.0:
	set(new_value):
		cell_spacing = new_value
		data_changed.emit()
## Which of this Layer's Cells will be activated at load time.
@export var active_cell_idx := 0:
	set(new_value):
		active_cell_idx = new_value
		data_changed.emit()
## The type of oscillator this Layer's Cells should use to play audio.
@export var oscillator := Oscillators.Oscillator.SINE:
	set(new_value):
		oscillator = new_value
		data_changed.emit()
## Generalization about the relative location of the Layer in pitch space.
@export var register := Constants.Register.BASS:
	set(new_value):
		register = new_value
		data_changed.emit()
## List of pitches assigned to the Layer's Cells.
@export var pitches: Array[Constants.SPNPitch] = []:
	set(new_value):
		pitches = new_value
		data_changed.emit()

## Editor helper only. Immediately sets pitches at load time if given a value (setter is called when
## the automaton is loaded).
@export var ambitus: Ambitus:
	set(new_value):
		for pitch: int in range(new_value.start, new_value.end + 1):
			pitches.append(pitch as Constants.SPNPitch)
		data_changed.emit()
