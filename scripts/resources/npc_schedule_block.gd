class_name NPCScheduleBlock
extends Resource

## One named time block: where the NPC stands during it.
@export var start_minute: int = 0
@export var end_minute: int = 0
@export var map_id: StringName = &"town"
@export var point_id: StringName
