class_name StatusHud
extends Label

func _process(_delta: float) -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	if game_state == null:
		text = ""
		return
	text = "DAY %d  %s  %s" % [game_state.day, game_state.get_time_text(), String(game_state.weather_id).to_upper()]
