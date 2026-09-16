class_name CellGraph
extends Graph
## NOT IMPLEMENTED.
## A Graph consisting of a collection of Cells.

const CELL = preload("uid://cq7uej5iw1y51")

# Parent provides a generic GraphSchema; narrow its type for type-safety and autocomplete
@onready var _my_schema := schema as CellGraphSchema

# Not @onreadys because they depend on schema (provided by parent at creation)
# ...initialize settings vars...


## Called from Main to get data of current Graph config.
func export_data() -> GraphSchema:
	return CellGraphSchema.new()


## Called from Main on clock timeout.
func update() -> void:
	pass
