extends Area2D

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
		get_node("/root/Main/Interface/JobBoardPanel").show()
		get_viewport().set_input_as_handled()
