class_name Ambitus
extends Resource
## Container for [code]start[/code] and [code]end[/code] pitches. Ensures that
## [code]end[/code] >= [code]start[/code].

@export var start := Constants.SPNPitch.A0
@export var end := Constants.SPNPitch.Bb0
var is_valid := false


func _init(p_start := Constants.SPNPitch.A0, p_end := Constants.SPNPitch.Bb0) -> void:
	if p_end <= p_start:
		printerr("Create Ambitus failed: end is less than start")
	else:
		self.start = p_start
		self.end = p_end
		self.is_valid = true
