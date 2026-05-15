class_name ContextMenu
extends PopupMenu
## Standard right-click context menu used throughout the application.

const _ID_EDIT_GRAPH := 0
const _ID_EDIT_LAYER := 1

var _targets: Dictionary[String, Control]


func _ready() -> void:
	SignalBus.context_menu_requested.connect(
		func(p_position: Vector2, targets: Array[Control]) -> void:
			position = p_position
			for target: Control in targets:
				if target is Graph:
					add_item("Edit graph...", _ID_EDIT_GRAPH)
					_targets["Graph"] = target
				if target is Layer:
					add_item("Edit layer...", _ID_EDIT_LAYER)
					_targets["Layer"] = target
			popup()
	)


func _on_id_pressed(id: int) -> void:
	match id:
		_ID_EDIT_GRAPH:
			SignalBus.edit_graph_requested.emit(_targets["Graph"])
		_ID_EDIT_LAYER:
			SignalBus.edit_layer_requested.emit(_targets["Layer"])


func _on_popup_hide() -> void:
	for i: int in range(item_count):
		remove_item(0)
