class_name Automaton
extends Node
## Handles the big-picture processes of the loaded Automaton.

## Editor helper only.
@export var test_schema: AutomatonSchema

var running := false:
	set(new_value):
		running = new_value
		@warning_ignore_start("standalone_ternary")
		_clock.start() if running else _clock.stop()
		SignalBus.running_toggled.emit(running)

var graphs: Array[Graph]
var _schema: AutomatonSchema

@onready var _clock: Timer = $Clock


func _ready() -> void:
	_clock.wait_time = 60 / (4 * float(Settings.tempo)) # Four 16ths per beat
	Debug.automaton = self
	_load_automaton_schema(test_schema.resource_path.split("/")[-1].split(".")[0], Config.AUTOMATA_PATH_DEV)
	_connect_signals()


func arrange_graphs() -> void:
	# Arrange Graphs on screen
	for graph: Graph in graphs:
		if graph.schema.position:
			graph.position = graph.schema.position
		else:
			graph.position = get_viewport().get_visible_rect().size / 2 - graph.size / 2 # TODO: Set positions dynamically


## Loads an AutomatonSchema from memory.
func _load_automaton_schema(filename: String, path: String) -> void:
	for child: Graph in graphs:
		child.free()
	graphs.clear()

	var new_automaton_schema: AutomatonSchema = load(path + filename + ".tres")
	_schema = new_automaton_schema
	print("Loaded AutomatonSchema from " + path + filename + ".tres")
	if path == Config.AUTOMATA_PATH_DEV:
		var bus_layout_path := path + filename + Config.BUS_SAVE_SUFFIX + ".tres"
		if FileAccess.file_exists(bus_layout_path):
			new_automaton_schema.bus_layout = load(bus_layout_path)
			print("Loaded AudioBusLayout from " + bus_layout_path)
	if new_automaton_schema.bus_layout: # May not exist if this is DEV and no layout was saved
		AudioServer.set_bus_layout(new_automaton_schema.bus_layout)

	# Create Graphs
	for graph_schema: GraphSchema in new_automaton_schema.graph_schemas:
		var new_graph: Graph
		if graph_schema is LayerGraphSchema:
			new_graph = LayerGraph.new()
		if graph_schema is CellGraphSchema:
			pass # TODO
		new_graph.schema = graph_schema
		graphs.append(new_graph)
		add_child(new_graph)

	arrange_graphs.call_deferred()
	SignalBus.load_completed.emit()


## Collects current config from Graphs and AudioServer and saves it to memory.
func _save_automaton_schema(filename: String, path: String) -> void:
	var new_automaton_schema := AutomatonSchema.new()
	new_automaton_schema.bus_layout = AudioServer.generate_bus_layout()
	for graph: Graph in graphs:
		new_automaton_schema.graph_schemas.append(graph.export_data())
	var full_path := path + filename + ".tres"
	var result: Error = ResourceSaver.save(new_automaton_schema, full_path)
	print("Saving AutomatonSchema ", full_path, " (", str(result), ")")
	if path == Config.AUTOMATA_PATH_DEV:
		var bus_layout_full_path := Config.AUTOMATA_PATH_DEV + filename + Config.BUS_SAVE_SUFFIX + ".tres"
		result = ResourceSaver.save(new_automaton_schema.bus_layout, bus_layout_full_path)
		print("Saving AudioBusLayout ", bus_layout_full_path, " (", str(result), ")")


## Organizational method that groups all signal connections and their lambdas together.
func _connect_signals() -> void:
	SignalBus.clear_pressed.connect(func() -> void: running = false)

	SignalBus.load_requested.connect(
		func(filename: String) -> void:
			running = false
			_load_automaton_schema(filename, Config.AUTOMATA_PATH)
	)
	SignalBus.save_requested.connect(
		func(filename: String) -> void: _save_automaton_schema(filename, Config.AUTOMATA_PATH)
	)
	SignalBus.start_stop_pressed.connect(func() -> void: running = !running)

	SignalBus.reset_pressed.connect(
		func() -> void:
			_load_automaton_schema(
				_schema.resource_path.split("/")[-1].split(".")[0],
				_schema.resource_path.rsplit("/", false, 1)[0] + "/")
			running = false
			SignalBus.reset_complete.emit()
	)


func _on_clock_timeout() -> void:
	for graph: Graph in graphs:
		graph.update()
