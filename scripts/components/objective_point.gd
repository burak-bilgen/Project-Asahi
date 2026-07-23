class_name ObjectivePoint
extends Interactable

## Map-side handle for a job objective. The point is visible and interactable
## only while it is the active objective target; advancing is the JobSystem's
## call, so no unique per-job scripts are needed.
@export var target_id: StringName

func _ready() -> void:
	if target_id == &"":
		target_id = name
	super()

func _process(_delta: float) -> void:
	var active := _is_active_target()
	var visual := get_node_or_null("Visual") as Node2D
	if visual != null and visual.visible != active:
		visual.visible = active
	if active and _player_nearby:
		_update_prompt()

func can_interact() -> bool:
	return _is_active_target()

func interact() -> void:
	var job_system: Variant = get_node_or_null("/root/JobSystem")
	if job_system != null:
		job_system.try_advance(target_id)

func _is_active_target() -> bool:
	var job_system: Variant = get_node_or_null("/root/JobSystem")
	return job_system != null and job_system.is_current_target(target_id)
