extends GPUParticles2D

## Rain is a weather-state visual, nothing more; gameplay stays readable.
func _process(_delta: float) -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	visible = game_state != null and game_state.weather_id == &"rain"
