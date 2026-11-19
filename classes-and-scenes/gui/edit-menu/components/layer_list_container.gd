class_name LayerListContainer
extends VBoxContainer

signal layer_added()

const _LIST_PLACEHOLDER_TEXT := "Edit new layer..."

@onready var _layer_list: ItemList = $LayerList

var _layers: Dictionary[String, Layer] = {}


func setup(layers: Array[Layer]) -> void:
	for layer: Layer in layers:
		var new_item_idx: int = _layer_list.add_item(layer.name)
		_layer_list.move_item(new_item_idx, 0)
		_layers[layer.name] = layer


func _on_add_layer_button_pressed() -> void:
	_layer_list.add_item(_LIST_PLACEHOLDER_TEXT)


func _on_layer_list_item_clicked(index: int, _at_position: Vector2, mouse_button_index: int) -> void:
	if mouse_button_index == MOUSE_BUTTON_LEFT:
		if _layer_list.get_item_text(index) == _LIST_PLACEHOLDER_TEXT:
			layer_added.emit()
		else:
			SignalBus.edit_menu_requested.emit(_layers[_layer_list.get_item_text(index)])
