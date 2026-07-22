class_name StatusHud
extends Label

## Art-bible cluster: day name, 12-hour time, money, weather — one quiet block.
var _player: Node2D

func _ready() -> void:
	add_theme_stylebox_override("normal", UiTheme.panel_style())
	var scene := get_tree().current_scene
	if scene != null:
		_player = scene.get_node_or_null("Player") as Node2D

func _process(delta: float) -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	if game_state == null:
		text = ""
		return
	text = "%s · %s\n$%d · %s" % [
		game_state.get_day_name(),
		game_state.get_time_text(),
		game_state.money,
		String(game_state.weather_id).capitalize(),
	]
	UiTheme.fade_if_covered(self, _player, delta)
