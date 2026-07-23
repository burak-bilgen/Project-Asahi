class_name JobObjectiveDefinition
extends Resource

## One step in a job. Types come from the shared objective vocabulary:
## collect, deliver, go_to, interact, repair.
@export var type: StringName = &"interact"
@export var map_id: StringName
@export var target_id: StringName
@export var text: String
