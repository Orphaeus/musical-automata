extends Node
## Draws Line2Ds in fun colors with cool curves between Layers/Cells in a Graph.

const VFX_LINK = preload("uid://1mjlwk4njmn")


func _ready() -> void:
	SignalBus.chain_updated.connect(_update)
	SignalBus.clear_pressed.connect(_on_clear_pressed)


func _update(graph: LayerGraph, chain: Array[Cell]) -> void:
	# Check each layer for the proper link
	for i: int in range(graph.get_children().size() - 1): # - 1; no outgoing link from final layer
		var source: Cell = chain[i]
		var target: Cell = chain[i + 1]
		var link_uid: String = str(i) + "-" + str(i + 1) # Label each layer's link to find it later

		var current_layer_link: VFXLink = get_node_or_null(NodePath(link_uid))
		if current_layer_link: # Won't exist on first cycle
			if current_layer_link.source == source and current_layer_link.target == target:
				continue # Skip this layer if the existing link is up to date
			current_layer_link.name += "X" # Free up name for replacement link
			current_layer_link.destroy()

		# Only reachable if no link exists or existing link is out of date
		var new_link: VFXLink = VFX_LINK.instantiate()
		new_link.name = link_uid
		new_link.source = source
		new_link.target = target
		add_child(new_link)


func _on_clear_pressed() -> void:
	for child: Node in get_children():
		child.queue_free()
