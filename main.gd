class_name Main
extends Node
## Loads, runs, and saves musical automata configurations.

## Editor helper only.
@export var automaton_schema: AutomatonSchema

var running := false:
	set(new_value):
		running = new_value
		@warning_ignore_start("standalone_ternary")
		_clock.start() if running else _clock.stop()
		_gui.update_label_text("running") if running else _gui.update_label_text("stopped")

@onready var _automaton: Automaton = %Automaton
@onready var _clock: Timer = $Clock
@onready var _gui: GUI = %GUI


func _ready() -> void:
	_connect_signals()
	_clock.wait_time = 60 / (4 * float(Settings.tempo)) # Four 16ths per beat
	_load_automaton_schema(automaton_schema.resource_path.split("/")[-1].split(".")[0], Config.AUTOMATA_PATH_DEV)
	_automaton.arrange_graphs.call_deferred()
	Debug.automaton = _automaton
	if Settings.use_debug:
		Debug.set_active.call_deferred(true, Debug.Flags.ALL)


## Organizational method that groups all signal connections and their lambdas together.
func _connect_signals() -> void:
	SignalBus.load_requested.connect(
		func(filename: String) -> void: _load_automaton_schema(filename, Config.AUTOMATA_PATH)
	)
	SignalBus.save_requested.connect(
		func(filename: String) -> void: _save_automaton_schema(filename, Config.AUTOMATA_PATH)
	)
	_gui.start_stop_toggled.connect(func() -> void: running = !running)

	_clock.timeout.connect(
		func() -> void:
			for graph: Graph in _automaton.get_children():
				graph.update()
	)


## Loads an AutomatonSchema from memory.
func _load_automaton_schema(filename: String, path: String) -> void:
	for child: Node in _automaton.get_children():
		child.free()

	var new_automaton_schema: AutomatonSchema = load(path + filename + ".tres")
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
		_automaton.add_child(new_graph)

	_automaton.arrange_graphs()




## Collects current config from Graphs and AudioServer and saves it to memory.
func _save_automaton_schema(filename: String, path: String) -> void:
	var new_automaton_schema := AutomatonSchema.new()
	new_automaton_schema.bus_layout = AudioServer.generate_bus_layout()
	for graph: Graph in _automaton.get_children():
		new_automaton_schema.graph_schemas.append(graph.export_data())
	var full_path := path + filename + ".tres"
	var result: Error = ResourceSaver.save(new_automaton_schema, full_path)
	print("Saving AutomatonSchema ", full_path, " (", str(result), ")")
	if path == Config.AUTOMATA_PATH_DEV:
		var bus_layout_full_path := Config.AUTOMATA_PATH_DEV + filename + Config.BUS_SAVE_SUFFIX + ".tres"
		result = ResourceSaver.save(new_automaton_schema.bus_layout, bus_layout_full_path)
		print("Saving AudioBusLayout ", bus_layout_full_path, " (", str(result), ")")


#region DEBUG

var _test_generations_start := 1000
var _test_generation := 0

func _run_tests(generations: int) -> void:
	_test_generations_start = generations
	_test_generation = generations
	Settings.tempo = 1000
	_clock.wait_time = 60 / float(Settings.tempo)
	_clock.start()


#func _on__clock_timeout_tests() -> void:
	#_test_generation -= 1
	#if _test_generation == 0:
		#running = false
		#for graph: LayerGraph in automaton.get_children():
			#var totals: Array[float] = []
			#totals.resize(len(graph.get_children()))
			#var stats: Array[int] = graph.get_stats()
			#for i in len(stats):
				#totals[i] += stats[i] / float(_test_generations_start)
			#print(totals)
