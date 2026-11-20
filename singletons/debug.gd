extends CanvasLayer
## Autoload containing decoupled debug utilities.

signal graph_update_finished(graph: Graph, budget: int, spent: float)
signal layer_update_finished(p_layer: Layer, graph_series: Array[Constants.SPNPitch], points_spent: float, volume: float, weights: Array[float])

enum Flags {
	ALL = 1,
	SERIES = 2,
	WEIGHTS = 4,
	POINTS = 8,
}

const _COLOR_LAYER_VOLUME_LABEL := Color(0.711, 0.441, 0.957, 1.0)
const _COLOR_MASTER_VOLUME_LABEL := Color(0.711, 0.441, 0.957, 1.0)
const _COLOR_POINTS_LABEL := Color(0.982, 0.913, 0.595, 1.0)
const _COLOR_SERIES_LABEL := Color(1.0, 0.0, 0.0, 1.0)
const _COLOR_WEIGHT_LABEL_MAX := Color(0.696, 0.996, 0.87, 1.0)
const _COLOR_WEIGHT_LABEL_MIN := Color(0.051, 0.219, 0.105, 1.0)

const _FONT_SIZE_MASTER_VOLUME_LABEL := 32
const _FONT_SIZE_TOTAL_POINTS_LABEL := 32

const _OFFSET_LAYER_VOLUME_LABEL := Vector2(32, 0)
const _OFFSET_MASTER_VOLUME_LABEL := Vector2(32, -64)
const _OFFSET_POINTS_LABEL := Vector2(18, -24)
const _OFFSET_SERIES_LABEL := Vector2(28, -24)
const _OFFSET_TOTAL_POINTS_LABEL := Vector2(0, -72)
const _OFFSET_WEIGHT_LABEL := Vector2(20, 64)

const _SUFFIX_LAYER_VOLUME_LABEL := "-volume"
const _SUFFIX_MASTER_VOLUME_LABEL := "-volume"
const _SUFFIX_POINTS_LABEL := "-points"
const _SUFFIX_SERIES_LABEL := "-series"
const _SUFFIX_TOTAL_POINTS_LABEL := "-total_points"
const _SUFFIX_WEIGHT_LABEL := "-weight"

const _TEXT_SERIES_LABEL := "X"

@export var flags := 0b0

## Set by main at start for now
var automaton: Automaton

var _active := false
var _graphs: Array[Graph]


func _ready() -> void:
	layer = 3

	SignalBus.automaton_data_changed.connect(_setup)

	graph_update_finished.connect(
		func(graph: LayerGraph, budget: int, points_remaining: float) -> void:
			if not _active:
				return

			# Update points display
			var label_name := graph.name + _SUFFIX_TOTAL_POINTS_LABEL
			var label_text :="Spent {} of {}".format([budget - points_remaining, budget], "{}")
			var old_label: Label = get_node_or_null(NodePath(label_name))
			if old_label:
				old_label.text = label_text
			else:
				var new_label := Label.new()
				new_label.name = label_name
				new_label.text = label_text
				new_label.modulate = _COLOR_POINTS_LABEL
				new_label.position = graph.global_position + _OFFSET_TOTAL_POINTS_LABEL
				new_label.add_theme_font_size_override(&"font_size", _FONT_SIZE_TOTAL_POINTS_LABEL)
				add_child(new_label)

			# Update volume displays
			label_name = graph.name + _SUFFIX_MASTER_VOLUME_LABEL
			label_text = str(snapped(graph.data.master_volume, 0.001))
			old_label = get_node_or_null(NodePath(label_name))
			if old_label:
				old_label.text = label_text
			else:
				var new_label := Label.new()
				new_label.name = label_name
				new_label.text = label_text
				new_label.modulate = _COLOR_MASTER_VOLUME_LABEL
				new_label.position = graph.global_position + Vector2(graph.size.x, 0) + _OFFSET_MASTER_VOLUME_LABEL
				new_label.add_theme_font_size_override(&"font_size", _FONT_SIZE_MASTER_VOLUME_LABEL)
				new_label.add_theme_color_override(&"font_outline_color", Color())
				new_label.add_theme_constant_override(&"outline_size", 8)
				add_child(new_label)

	)

	layer_update_finished.connect(
		func(p_layer: Layer, graph_series: Array[Constants.SPNPitch], points_spent: float, volume: float, weights: Array[float]) -> void:
			if not _active:
				return
			var layer_cells: Array[Cell] = p_layer.get_cells()

			# Update series labels
			for cell: Cell in layer_cells:
				var label: Label = get_node_or_null(NodePath(p_layer.name + " " + cell.name + _SUFFIX_SERIES_LABEL))
				if label:
					label.visible = cell.pitch in graph_series

			# Update point spend label
			var label_name := p_layer.name + _SUFFIX_POINTS_LABEL
			var old_label: Label = get_node_or_null(NodePath(label_name))
			if old_label:
				old_label.free()
			if points_spent > 0:
				var new_label := Label.new()
				new_label.name = label_name
				new_label.position = p_layer.active_cell.global_position + _OFFSET_POINTS_LABEL
				new_label.text = str(snapped(points_spent, 0.01))
				new_label.modulate = _COLOR_POINTS_LABEL
				new_label.add_theme_color_override(&"font_outline_color", Color())
				new_label.add_theme_constant_override(&"outline_size", 8)
				add_child(new_label)

			# Update volume label
			label_name = p_layer.name + _SUFFIX_LAYER_VOLUME_LABEL
			var label_text := str(snapped(volume, 0.001))
			old_label = get_node_or_null(NodePath(label_name))
			if old_label:
				old_label.text = label_text
			else:
				var new_label := Label.new()
				new_label.name = label_name
				new_label.text = label_text
				new_label.modulate = _COLOR_LAYER_VOLUME_LABEL
				new_label.position = p_layer.global_position + Vector2(p_layer.size.x, 0) + _OFFSET_LAYER_VOLUME_LABEL
				new_label.add_theme_color_override(&"font_outline_color", Color())
				new_label.add_theme_constant_override(&"outline_size", 8)
				add_child(new_label)

			# Update weight labels
			for cell: Cell in layer_cells:
				var label: Label = get_node_or_null(NodePath(p_layer.name + " " + cell.name + _SUFFIX_WEIGHT_LABEL))
				if label:
					var weight: float = weights[layer_cells.find(cell)]
					label.text = "%*.*f" % [3, 1, snapped(weight, 0.001)]
					var max_weight: float = weights.max() # More type-safe than doing it in the next line?
					label.modulate = _COLOR_WEIGHT_LABEL_MIN.lerp(_COLOR_WEIGHT_LABEL_MAX, weight / max_weight)
	)


func set_active(new_value: bool, p_flags: int) -> void:
	_active = new_value
	flags = p_flags
	if _active:
		_setup()
	else:
		for child: Node in get_children():
			child.queue_free()


func _setup() -> void:
	for child: Node in get_children():
		child.free()

	_graphs.assign(automaton.graphs)

	for graph: Graph in _graphs:
		if graph is LayerGraph:
			for graph_layer: Layer in (graph as LayerGraph).get_layers():
				var cells: Array[Cell] = graph_layer.get_cells()
				if flags && Flags.SERIES:
					for cell: Cell in cells:
						var new_label := Label.new()
						new_label.name = graph_layer.name + " " + cell.name + _SUFFIX_SERIES_LABEL
						new_label.position = cell.global_position + _OFFSET_SERIES_LABEL
						new_label.text = _TEXT_SERIES_LABEL
						new_label.modulate = _COLOR_SERIES_LABEL
						add_child(new_label)
				if flags && Flags.WEIGHTS:
					for cell: Cell in cells:
						var new_label := Label.new()
						new_label.name = graph_layer.name + " " + cell.name + _SUFFIX_WEIGHT_LABEL
						new_label.position = cell.global_position + _OFFSET_WEIGHT_LABEL
						new_label.text = "0.0"
						new_label.modulate = _COLOR_WEIGHT_LABEL_MIN
						add_child(new_label)
		if graph is CellGraph:
			pass # TODO
