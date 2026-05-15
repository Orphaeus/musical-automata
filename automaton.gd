class_name Automaton
extends Node
## Handles the big picture processes of the loaded Automaton.


func arrange_graphs() -> void:
	# Arrange Graphs on screen
	for graph: Graph in get_children():
		if graph.schema.position:
			graph.position = graph.schema.position
		else:
			graph.position = get_viewport().get_visible_rect().size / 2 - graph.size / 2 # TODO: Set positions dynamically
