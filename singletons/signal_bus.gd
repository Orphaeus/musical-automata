extends Node
## Autoload global bus for facilitating communication between scenes.

@warning_ignore_start("unused_signal")
# GUI
signal clear_pressed()
signal automaton_saved(filename: String, path: String)
signal graph_setting_changed(setting_name: String, new_value: float)

# VFX
## Emitted on behalf of a LayerGraph
signal chain_updated(graph: LayerGraph, chain: Array[Cell])
