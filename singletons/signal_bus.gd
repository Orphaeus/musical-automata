extends Node
## Autoload global bus for facilitating wide-ranging communication across the scene tree.

@warning_ignore_start("unused_signal")
# GUI
signal automaton_saved(filename: String, path: String)
signal clear_pressed()
signal context_menu_requested(position: Vector2, targets: Array[Control])
signal edit_graph_requested(graph: Graph)
signal edit_layer_requested(layer: Layer)
signal graph_setting_changed(setting_name: String, new_value: float)

# VFX
## Emitted on behalf of a LayerGraph
signal chain_updated(graph: LayerGraph, chain: Array[Cell])
