extends Sprite2D

## Parcel shown above the player's head while a deliver-type objective runs.
func _process(_delta: float) -> void:
	var job_system: Variant = get_node_or_null("/root/JobSystem")
	visible = job_system != null and job_system.is_carrying()
