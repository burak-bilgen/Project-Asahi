extends Node

## TimeSystem autoload: day closure. rollover() is the pure, synchronous
## state transition (testable); sleep_to_next_day() dresses it with a fade.
const WEATHER_TABLE := {&"clear": 55, &"cloudy": 20, &"rain": 25}

func rollover() -> void:
	var game_state := _state()
	if game_state == null:
		return
	game_state.day += 1
	game_state.time_minutes = game_state.START_TIME_MINUTES
	game_state.weather_id = _roll_weather()
	game_state.map_id = &"home"
	game_state.spawn_id = &"bedside"
	var event_bus := _bus()
	if event_bus != null:
		event_bus.day_started.emit(game_state.day)
	var save_service := get_node_or_null("/root/SaveService")
	if save_service != null:
		save_service.save_game_state(game_state)

func sleep_to_next_day() -> void:
	var scene_router := get_node_or_null("/root/SceneRouter")
	var audio_service: Variant = get_node_or_null("/root/AudioService")
	if audio_service != null:
		audio_service.play_sfx(&"sleep")
	if scene_router == null:
		rollover()
		return
	scene_router.fade_out_in(func() -> void:
		rollover()
		scene_router.change_map(&"home", &"bedside")
	)

func _roll_weather() -> StringName:
	var roll := randi() % 100
	var cursor := 0
	for weather_id: StringName in WEATHER_TABLE:
		cursor += WEATHER_TABLE[weather_id]
		if roll < cursor:
			return weather_id
	return &"clear"

func _state() -> Node:
	return get_node_or_null("/root/GameState")

func _bus() -> Node:
	return get_node_or_null("/root/EventBus")
