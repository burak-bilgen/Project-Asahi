extends Area2D

@export var destination_map: StringName
@export var destination_spawn: StringName
var _player_nearby := false

func _on_body_entered(body: Node2D) -> void:
	_player_nearby = body.name == "Player"
	$Prompt.visible = _player_nearby

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		_player_nearby = false
		$Prompt.hide()

func _unhandled_input(event: InputEvent) -> void:
	if _player_nearby and event.is_action_pressed("interact"):
		var scene_router: Variant = get_node_or_null("/root/SceneRouter")
		if scene_router == null:
			return
		scene_router.change_map(destination_map, destination_spawn)
		get_viewport().set_input_as_handled()
