class_name LayerGraphModeOptions
extends VBoxContainer
## Mode for the EditMenu which specifically deals with editing a Graph.

signal setting_changed(setting: String, new_value: Variant)

var _layer_graph: LayerGraph

@onready var _budget_option: SliderOption = $BudgetOption
@onready var _duration_bias_strength_option: SliderOption = $DurationBiasStrengthOption
@onready var _layer_list_container: LayerListContainer = $LayerListContainer
@onready var _nearby_bonus_option: SliderOption = $NearbyBonusOption
@onready var _non_series_cost_option: SliderOption = $NonSeriesCostOption
@onready var _nonseries_nearby_bonus: SliderOption = $NonseriesNearbyBonus
@onready var _register_cost_scalars_option: RegisterOption = $RegisterCostScalarsOption
@onready var _register_duration_biases_option: RegisterOption = $RegisterDurationBiasesOption
@onready var _series_bonus_option: SliderOption = $SeriesBonusOption
@onready var _series_dropdown_option_button: OptionButton = $SeriesDropdownOption/OptionButton
@onready var _spacing_slider_option: SliderOption = $SpacingSliderOption
@onready var _stepwise_bias_option: SliderOption = $StepwiseBiasOption
@onready var _tonic_dropdown_option_button: OptionButton = $TonicDropdownOption/OptionButton


func setup(layer_graph: LayerGraph) -> void:
	_budget_option.setup(layer_graph.data.budget)

	_duration_bias_strength_option.setup(layer_graph.data.duration_bias_strength)

	_layer_list_container.setup(layer_graph.get_layers())
	_layer_list_container.layer_added.connect(_on_layer_list_container_layer_added)

	_nearby_bonus_option.setup(layer_graph.data.stepwise_resolution_bonus)

	_non_series_cost_option.setup(layer_graph.data.non_series_base_cost)

	_nonseries_nearby_bonus.setup(layer_graph.data.non_series_resolution_bonus_scalar)

	_register_cost_scalars_option.setup({
		Constants.Register.ALTO: layer_graph.data.register_cost_scalars[Constants.Register.ALTO],
		Constants.Register.BASS: layer_graph.data.register_cost_scalars[Constants.Register.BASS],
		Constants.Register.SOPRANO: layer_graph.data.register_cost_scalars[Constants.Register.SOPRANO],
		Constants.Register.TENOR: layer_graph.data.register_cost_scalars[Constants.Register.TENOR],
	})

	_register_duration_biases_option.setup({
		Constants.Register.ALTO: layer_graph.data.register_duration_biases[Constants.Register.ALTO],
		Constants.Register.BASS: layer_graph.data.register_duration_biases[Constants.Register.BASS],
		Constants.Register.SOPRANO: layer_graph.data.register_duration_biases[Constants.Register.SOPRANO],
		Constants.Register.TENOR: layer_graph.data.register_duration_biases[Constants.Register.TENOR],
	})

	_series_bonus_option.setup(layer_graph.data.series_bonus)

	for series: String in Constants.Series:
		_series_dropdown_option_button.add_item(series)
	var series_str: String = Constants.Series.find_key(layer_graph.data.series)
	for i: int in range(_series_dropdown_option_button.item_count):
		if _series_dropdown_option_button.get_item_text(i) == series_str:
			_series_dropdown_option_button.select(i)

	_spacing_slider_option.setup(layer_graph.data.layer_spacing)

	_stepwise_bias_option.setup(layer_graph.data.stepwise_motion_bias)

	var notes_list: Array[String] = Constants.NOTES_FLATS if Settings.prefer_flats else Constants.NOTES_SHARPS
	for note: String in notes_list:
		_tonic_dropdown_option_button.add_item(note)
	var tonic_str: String = Constants.Tonic.find_key(layer_graph.data.tonic)
	for i: int in range(_tonic_dropdown_option_button.item_count):
		if _tonic_dropdown_option_button.get_item_text(i) == tonic_str:
			_tonic_dropdown_option_button.select(i)


func _on_budget_option_value_changed(new_value: float) -> void:
	setting_changed.emit("budget", new_value)


func _on_duration_bias_strength_option_value_changed(new_value: float) -> void:
	setting_changed.emit("duration_bias_strength", new_value)


func _on_layer_list_container_layer_added() -> void:
	SignalBus.create_layer_requested.emit(_layer_graph)


func _on_nearby_bonus_option_value_changed(new_value: float) -> void:
	setting_changed.emit("stepwise_resolution_bonus", new_value)


func _on_non_series_cost_option_value_changed(new_value: float) -> void:
	setting_changed.emit("non_series_base_cost", new_value)


func _on_nonseries_nearby_bonus_value_changed(new_value: float) -> void:
	setting_changed.emit("non_series_resolution_bonus_scalar", new_value)


func _on_series_dropdown_option_item_selected(item_text: String) -> void:
	setting_changed.emit("series", Constants.Series[item_text])


func _on_spacing_slider_option_value_changed(new_value: float) -> void:
	setting_changed.emit("layer_spacing", new_value)


func _on_register_cost_scalars_option_value_changed(register: Constants.Register, new_value: float) -> void:
	setting_changed.emit("register_cost_scalars", [register, new_value])


func _on_register_duration_biases_option_value_changed(register: Constants.Register, new_value: float) -> void:
	setting_changed.emit("register_duration_biases", [register, new_value])


func _on_stepwise_bias_option_value_changed(new_value: float) -> void:
	setting_changed.emit("stepwise_motion_bias", new_value)


func _on_tonic_dropdown_option_item_selected(item_text: String) -> void:
	setting_changed.emit("tonic", Constants.Tonic[item_text])
