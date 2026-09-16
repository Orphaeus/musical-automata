class_name AutomatonSchema
extends Resource
## Contains a list of GraphSchemas. Used by automaton.gd to construct an automaton.

@export var bus_layout: AudioBusLayout # Will be constructed if not provided
@export var graph_schemas: Array[GraphSchema] = []
