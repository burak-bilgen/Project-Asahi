extends Label

func _process(_delta: float) -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	if game_state != null:
		text = "$%d  |  %s" % [game_state.money, game_state.get_objective_text()]
