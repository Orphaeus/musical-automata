extends Node
## Autoload global bus for facilitating wide-ranging communication across the scene tree.

@warning_ignore_start("unused_signal")
# GUI
signal clear_pressed()
signal context_menu_requested(position: Vector2, targets: Array[Control])
signal edit_menu_requested(target: Control)
signal graph_setting_changed(setting_name: String, new_value: float)
signal load_requested()
signal reset_pressed()
signal save_requested(filename: String, path: String)

# VFX
## Emitted on behalf of a LayerGraph
signal chain_updated(graph: LayerGraph, chain: Array[Cell])
