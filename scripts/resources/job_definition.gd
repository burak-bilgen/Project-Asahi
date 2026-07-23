class_name JobDefinition
extends Resource

## Authored, immutable job data. Runtime progress lives in GameState
## (active_job_id + job_objective_index), never here.
@export var id: StringName
@export var title: String
@export_multiline var description: String
@export var reward_money: int = 0
@export var reward_reputation: int = 0
@export var min_reputation: int = 0
@export var objectives: Array[JobObjectiveDefinition] = []
