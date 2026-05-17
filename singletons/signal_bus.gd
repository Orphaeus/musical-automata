extends Node
## Autoload global bus for facilitating wide-ranging communication across the scene tree.

@warning_ignore_start("unused_signal")
# GUI
signal clear_pressed()
signal context_menu_requested(position: Vector2, targets: Array[Control])
signal create_graph_requested()
signal create_layer_requested(parent: LayerGraph)
signal edit_menu_requested(target: Control)
signal load_requested(filename: String)
signal reset_pressed()
signal save_requested(filename: String)

# Misc
signal automaton_data_changed()

# VFX
## Emitted on behalf of a LayerGraph
signal chain_updated(graph: LayerGraph, chain: Array[Cell])
