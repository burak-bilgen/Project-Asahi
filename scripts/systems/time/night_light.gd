class_name NightLight
extends PointLight2D

## Warm localized light that fades in for the dark periods. Per the art bible,
## warmth is earned and localized — lamps and windows carry the night.
@export var glow_energy := 0.9

func _process(_delta: float) -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	if game_state == null:
		return
	# Rainy days are dim enough to deserve the lamps early.
	var factor := _night_factor(game_state.time_minutes)
	if game_state.weather_id == &"rain":
		factor = maxf(factor, 0.45)
	energy = glow_energy * factor

func _night_factor(minutes: int) -> float:
	if minutes >= 480 and minutes <= 990:
		return 0.0
	if minutes > 990 and minutes < 1110:
		return inverse_lerp(990.0, 1110.0, float(minutes))
	if minutes >= 390 and minutes < 480:
		return 1.0 - inverse_lerp(390.0, 480.0, float(minutes))
	return 1.0
