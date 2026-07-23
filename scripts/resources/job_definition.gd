class_name JobDefinition
extends Resource

## Authored, immutable job data. Runtime progress lives in GameState
## (active_job_id + job_objective_index), never here.
@export var id: StringName
@export var title: String
@export_multiline var description: String
@export var reward_money: int = 0
@export var reward_reputation: int = 0
@export var reward_materials: Dictionary = {}
@export var min_reputation: int = 0
## Reliable postings ignore the daily rotation (GDD: a few reliable jobs stay).
@export var always_available: bool = false
@export var objectives: Array[JobObjectiveDefinition] = []
