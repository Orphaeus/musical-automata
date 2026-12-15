class_name Main
extends Node

@onready var _automaton_viewport: SubViewport = %AutomatonViewport
@onready var _glow_sub_viewport: SubViewport = %GlowSubViewport
@onready var _gui: GUI = %GUI


func _ready() -> void:
	OS.add_logger(CustomLogger.new(_gui))
	if Settings.use_debug:
		Debug.set_active.call_deferred(true, Debug.Flags.ALL)
	# Share AutomatonViewport's World2d with GlowSubViewport
	_glow_sub_viewport.set_world_2d.call_deferred(_automaton_viewport.get_world_2d())
	# Copy automaton demo files to user:// so they can be accessed in the web build
	if not DirAccess.dir_exists_absolute(Config.AUTOMATA_PATH):
		var error: Error = DirAccess.make_dir_absolute(Config.AUTOMATA_PATH)
		if error:
			printerr("Make dir failed (", error, ")")
			return
		else:
			print("Made user:// dir sucessfully")
	else:
		print("user://automata/ found")
	for source: String in ResourceLoader.list_directory(Config.AUTOMATA_PATH_DEV):
		var schema: AutomatonSchema = ResourceLoader.load(Config.AUTOMATA_PATH_DEV + source)
		var error: Error = ResourceSaver.save(schema, Config.AUTOMATA_PATH + source)
		if error:
			printerr("Copy file ", source, " (", error, ")")
		else:
			print("Copied file ", source)


class CustomLogger extends Logger:
	var gui: GUI

	func _init(p_gui: GUI) -> void:
		gui = p_gui


	# Note that this method is not called for messages that use
	# `push_error()` and `push_warning()`, even though these are printed to stderr.
	func _log_message(message: String, error: bool) -> void:
		# Do something with `message`.
		# `error` is `true` for messages printed to the standard error stream (stderr) with `print_error()`.
		# Note that this method will be called from threads other than the main thread, possibly at the same
		# time, so you will need to have some kind of thread-safety as part of it, like a Mutex.
		gui.add_log_message(message)


	func _log_error(
			function: String,
			file: String,
			line: int,
			code: String,
			rationale: String,
			editor_notify: bool,
			error_type: int,
			script_backtraces: Array[ScriptBacktrace]
	) -> void:
		# Do something with the error. The error text is in `rationale`.
		# See the Logger class reference for details on other parameters.
		# Note that this method will be called from threads other than the main thread, possibly at the same
		# time, so you will need to have some kind of thread-safety as part of it, like a Mutex.
		# We're not explicitly using multiple threads... maybe can get away without thead-safety measures?
		var traces_str := ""
		for backtrace: ScriptBacktrace in script_backtraces:
			traces_str += "\n" + backtrace.format()
		gui.add_log_message("[color=ff9999][b]ERROR:[/b] " + traces_str + "\n[i]" + code + "[/i][/color]")
