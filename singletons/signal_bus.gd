extends Node
## Autoload global bus for facilitating wide-ranging communication across the scene tree.

@warning_ignore_start("unused_signal")
# GUI
signal clear_pressed()
signal context_menu_requested(position: Vector2, targets: Array[Control])
signal edit_menu_requested(target: Control)
signal reset_complete()
signal reset_pressed()
signal start_stop_pressed()

# Misc
signal automaton_data_changed()
signal create_graph_requested()
signal create_layer_requested(parent: LayerGraph)
signal load_completed()
signal load_requested(filename: String)
signal running_toggled(new_state: bool)
signal save_requested(filename: String)

# VFX
## Emitted on behalf of a LayerGraph
signal chain_updated(graph: LayerGraph, chain: Array[Cell])
