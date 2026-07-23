class_name DayLighting
extends CanvasModulate

## Period-based ambient tint: the cheapest way to make the day loop felt.
## Colors follow the art bible's morning / afternoon / sunset / night board.
## Sits on the default canvas, so the world tints but the UI stays crisp.
const KEYS := [
	[0, Color("2e3a58")],
	[300, Color("46527c")],
	[420, Color("f0d4ac")],
	[540, Color("ffffff")],
	[960, Color("ffffff")],
	[1110, Color("f0b080")],
	[1200, Color("7a7fa8")],
	[1320, Color("38436a")],
	[1440, Color("2e3a58")],
]

## Weather multiplies the period tint: gray for cloudy, cold blue for rain.
const WEATHER_TINT := {
	&"clear": Color(1, 1, 1),
	&"cloudy": Color(0.9, 0.93, 0.98),
	&"rain": Color(0.72, 0.78, 0.9),
}

func _process(_delta: float) -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	if game_state == null:
		return
	color = _color_at(game_state.time_minutes) * WEATHER_TINT.get(game_state.weather_id, Color(1, 1, 1))

func _color_at(minutes: int) -> Color:
	for index in KEYS.size() - 1:
		var start: Array = KEYS[index]
		var end: Array = KEYS[index + 1]
		if minutes >= start[0] and minutes <= end[0]:
			var weight := inverse_lerp(float(start[0]), float(end[0]), float(minutes))
			return (start[1] as Color).lerp(end[1], weight)
	return KEYS[0][1]
