extends Interactable

@export var destination_map: StringName
@export var destination_spawn: StringName

func interact() -> void:
	var scene_router: Variant = get_node_or_null("/root/SceneRouter")
	if scene_router == null:
		return
	scene_router.change_map(destination_map, destination_spawn)
