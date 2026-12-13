class_name LayerGraphModeOptions
extends VBoxContainer
## Mode for the EditMenu which specifically deals with editing a Graph.

signal setting_changed(setting: String, new_value: Variant)

var target: LayerGraph

@onready var _budget_option: SliderOption = $BudgetOption
@onready var _duration_bias_strength_option: SliderOption = $DurationBiasStrengthOption
@onready var _layer_list_container: LayerListContainer = $LayerListContainer
@onready var _nearby_bonus_option: SliderOption = $NearbyBonusOption
@onready var _non_series_cost_option: SliderOption = $NonSeriesCostOption
@onready var _non_series_nearby_bonus: SliderOption = $NonseriesNearbyBonus
@onready var _register_cost_scalars_option: RegisterOption = $RegisterCostScalarsOption
@onready var _register_duration_biases_option: RegisterOption = $RegisterDurationBiasesOption
@onready var _series_bonus_option: SliderOption = $SeriesBonusOption
@onready var _series_dropdown_option: DropdownOption = $SeriesDropdownOption
@onready var _spacing_slider_option: SliderOption = $SpacingSliderOption
@onready var _stepwise_bias_option: SliderOption = $StepwiseBiasOption
@onready var _tonic_dropdown_option: DropdownOption = $TonicDropdownOption


func setup(layer_graph: LayerGraph) -> void:
	target = layer_graph

	_budget_option.setup(layer_graph.data.budget)
	_budget_option.value_changed.connect( # Connect signals manually, AFTER setup so they don't fire at setup
		func budget_changed(new_value: float) -> void:
			setting_changed.emit("budget", new_value)
	)

	_duration_bias_strength_option.setup(layer_graph.data.duration_bias_strength)
	_duration_bias_strength_option.value_changed.connect(
		func duration_bias_strength_changed(new_value: float) -> void:
			setting_changed.emit("duration_bias_strength", new_value)
	)

	_layer_list_container.setup(layer_graph.get_layers())
	_layer_list_container.layer_added.connect(
		func layer_list_layer_added() -> void:
			SignalBus.create_layer_requested.emit(target)
	)

	_nearby_bonus_option.setup(layer_graph.data.stepwise_resolution_bonus)
	_nearby_bonus_option.value_changed.connect(
		func nearby_bonus_changed(new_value: float) -> void:
			setting_changed.emit("stepwise_resolution_bonus", new_value)
	)

	_non_series_cost_option.setup(layer_graph.data.non_series_base_cost)
	_non_series_cost_option.value_changed.connect(
		func non_series_cost_changed(new_value: float) -> void:
			setting_changed.emit("non_series_base_cost", new_value)
	)

	_non_series_nearby_bonus.setup(layer_graph.data.non_series_resolution_bonus_scalar)
	_non_series_nearby_bonus.value_changed.connect(
		func non_series_cost_changed(new_value: float) -> void:
			setting_changed.emit("non_series_resolution_bonus_scalar", new_value)
	)

	_register_cost_scalars_option.setup({
		Constants.Register.ALTO: layer_graph.data.register_cost_scalars[Constants.Register.ALTO],
		Constants.Register.BASS: layer_graph.data.register_cost_scalars[Constants.Register.BASS],
		Constants.Register.SOPRANO: layer_graph.data.register_cost_scalars[Constants.Register.SOPRANO],
		Constants.Register.TENOR: layer_graph.data.register_cost_scalars[Constants.Register.TENOR],
	})
	_register_cost_scalars_option.value_changed.connect(
		func register_cost_scalars_changed(register: Constants.Register, new_value: float) -> void:
			setting_changed.emit("register_cost_scalars", [register, new_value])
	)

	_register_duration_biases_option.setup({
		Constants.Register.ALTO: layer_graph.data.register_duration_biases[Constants.Register.ALTO],
		Constants.Register.BASS: layer_graph.data.register_duration_biases[Constants.Register.BASS],
		Constants.Register.SOPRANO: layer_graph.data.register_duration_biases[Constants.Register.SOPRANO],
		Constants.Register.TENOR: layer_graph.data.register_duration_biases[Constants.Register.TENOR],
	})
	_register_duration_biases_option.value_changed.connect(
		func register_duration_biases_changed(register: Constants.Register, new_value: float) -> void:
			setting_changed.emit("register_duration_biases", [register, new_value])
	)

	_series_bonus_option.setup(layer_graph.data.series_bonus)
	_series_bonus_option.value_changed.connect(
		func series_bonus_changed(new_value: float) -> void:
			setting_changed.emit("series_bonus", new_value)
	)

	for series_type_name: String in Constants.SeriesType:
		_series_dropdown_option.option_button.add_item(series_type_name.capitalize())
	var series_str: String = Constants.SeriesType.find_key(layer_graph.data.series_type)
	for i: int in range(_series_dropdown_option.option_button.item_count):
		if _series_dropdown_option.option_button.get_item_text(i) == series_str.capitalize():
			_series_dropdown_option.option_button.select(i)
	_series_dropdown_option.item_selected.connect(
		func series_changed(item_text: String) -> void:
			setting_changed.emit("series_type", Constants.SeriesType[item_text.to_snake_case().to_upper()])
	)

	_spacing_slider_option.setup(layer_graph.data.layer_spacing)
	_spacing_slider_option.value_changed.connect(
		func spacing_changed(new_value: float) -> void:
			setting_changed.emit("layer_spacing", new_value)
	)

	_stepwise_bias_option.setup(layer_graph.data.stepwise_motion_bias)
	_stepwise_bias_option.value_changed.connect(
		func stepwise_bias_changed(new_value: float) -> void:
			setting_changed.emit("stepwise_motion_bias", new_value)
	)

	var notes_list: Array[String] = Constants.NOTES_FLATS if Settings.prefer_flats else Constants.NOTES_SHARPS
	for note: String in notes_list:
		_tonic_dropdown_option.option_button.add_item(note)
	var tonic_str: String = Constants.Tonic.find_key(layer_graph.data.tonic)
	for i: int in range(_tonic_dropdown_option.option_button.item_count):
		if _tonic_dropdown_option.option_button.get_item_text(i) == tonic_str:
			_tonic_dropdown_option.option_button.select(i)
	_tonic_dropdown_option.item_selected.connect(
		func tonic_changed(item_text: String) -> void:
			setting_changed.emit("tonic", Constants.Tonic[item_text])
	)


func refresh() -> void:
	setup(target)
