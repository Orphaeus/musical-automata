class_name LayerGraphSchema
extends GraphSchema
## Contains a list of LayerSchemas and settings for the LayerGraph.

@export_group("Pitch")
## Pitch to base series calculations on.
@export var tonic := Constants.Tonic.NONE:
	set(new_value):
		tonic = new_value
		series = Constants.get_series(series_type, tonic)
## Series to use for selecting pitches in each Layer. Sets series_pitches at load time.
@export var series_type := Constants.SeriesType.NONE:
	set(new_value):
		series_type = new_value
		series = Constants.get_series(series_type, tonic)
## List of pitches included in the selected series. Usually not set directly.
var series: Array[Constants.SPNPitch] = []

@export_subgroup("Pitch Selection")
@export_subgroup("Pitch Selection/Cost")
# Cost is exclusively a vertical constraint. It influences entropy between layers.
## Number of points available to be spent while traversing the Graph's Layers.
@export_range(0, 100, 1) var budget := 30
## Base cost for Cells with pitches not in the graph's selected series.
@export_range(0, 100, 1) var non_series_base_cost := 20
## Cost penalty applied to non-overtones based on register.
@export var register_cost_scalars: Dictionary[Constants.Register, float] = {
	Constants.Register.BASS: 2.0,
	Constants.Register.TENOR: 1.2,
	Constants.Register.ALTO: 1.05,
	Constants.Register.SOPRANO: 1.0,
}
@export_subgroup("Pitch Selection/Weight")
# Weights are based on the bass and series but mostly constrain horizontally. They primarily influence entropy within a layer.
## Weight bonus for Cells in the graph's selected series.
@export_range(0, 100, 5, "prefer_slider") var series_bonus := 25
## Meta-setting for obfuscating stepwise bonus details in GUI.
@export_range(0.0, 1.0, 0.05) var stepwise_motion_bias := 0.25:
	set(new_value):
		stepwise_motion_bias = new_value
		# TODO: Definitely check these
		max_stepwise_bonus = int(new_value) * 100
		min_stepwise_bonus_fract = 1.0 - new_value
		stepwise_bonus_decay_rate = new_value
## Weight bonus for immediate neighbors of the active Cell.
@export_range(0, 100, 5, "prefer_slider") var max_stepwise_bonus := 25
## Any Cells with a stepwise bonus that has decayed to lower than this fraction of max_stepwise_bonus will receive no bonus.
@export_range(0.0, 1.0, 0.1) var min_stepwise_bonus_fract := 0.4
## Rate at which the stepwise weight bonus decays the further a Cell is from the active one.
@export_range(0.0, 1.0, 0.1) var stepwise_bonus_decay_rate :=  0.2
## Extra bonus given to *nearby* Cells in the graph's selected series.
@export_range(0, 100, 5, "prefer_slider") var stepwise_resolution_bonus := 25
## Scalar for stepwise_resolution_bonus if active Cell is not in series.
@export_range(1.0, 3.0, 0.1) var non_series_resolution_bonus_scalar := 1.5


@export_group("Rhythm Selection")
## Allows tuning of rhythmic activity on a register-by-register basis. Normalized to support
## addition of shorter/longer durations (0.0 is the shortest duration, 1.0 is the longest).
@export var register_duration_biases: Dictionary[Constants.Register, float] = {
	Constants.Register.BASS: 1.0,
	Constants.Register.TENOR: 0.8,
	Constants.Register.ALTO: 0.6,
	Constants.Register.SOPRANO: 0.5,
}
## How strong the duration bias is at its greatest point.
@export_range(0, 100, 5, "prefer_slider") var duration_bias_strength := 30


@export_group("Volume")
## Master volume for the whole Graph. Influences individual Layer volumes based on settings. Capped
## to prevent distortion that occurs above ~ -12.0dB
@export_range(0.0, Constants.MAX_VOLUME, 0.01) var master_volume := 0.25:
	set(new_value):
		master_volume = clampf(new_value, 0.0, Constants.MAX_VOLUME)

@export_subgroup("Volume Selection")
## Largest change that may be made to a Layer's level in one tick.
@export_range(0.0, 0.5, 0.005, "prefer_slider") var layer_max_increment := 0.005
## Largest change that may be made to the master level in one tick.
@export_range(0.0, 0.5, 0.005, "prefer_slider") var master_max_increment := 0.005
## How strongly the master level influences the level selections of each Layer. Layer levels are
## lerped by this fraction toward the master volume AFTER their individual adjustments are made.
@export_range(0.0, 1.0, 0.05) var master_influence := 0.25


@export_group("")
## How far apart the Graph's Layers are on the screen (in pixels).
@export var layer_spacing := 75
## Describes each Layer in the LayerGraph.
@export var layer_schemas: Array[LayerSchema] = []
