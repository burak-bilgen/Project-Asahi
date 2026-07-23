class_name NPCData
extends Resource

## Authored, immutable NPC data. Runtime state (talk count) stays on the node.
@export var id: StringName
@export var display_name: String
@export var sheet: Texture2D
@export var lines: Array[String] = []
@export var schedule: Array[NPCScheduleBlock] = []
