@abstract class_name Graph
extends BoxContainer
## Abstract base class for LayerGraph and CellGraph.

## Describes how this Graph should be set up (type, settings, etc). "Overridden" by subclasses
## to ensure correct GraphSchema subclass is received. Serves as a backup with which to reset data.
var schema: GraphSchema
## Live copy of schema data, can be modified at runtime. Not used when creating the Graph so it is
## left to instances to implement it, allowing them to declare a more specific type.
# var data: LayerGraphSchema OR CellGraphSchema

## Called from Main to get data of current Graph config.
@abstract func export_config() -> GraphSchema


## Called from Main on clock timeout.
@abstract func update() -> void
