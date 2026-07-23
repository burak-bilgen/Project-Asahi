extends Node

## AudioService autoload: synthesized ambience follows map and weather,
## one-shot SFX play through a tiny round-robin pool. Volume persists.
const SFX := {
	&"footstep": preload("res://assets/audio/sfx/footstep.wav"),
	&"ui_confirm": preload("res://assets/audio/sfx/ui_confirm.wav"),
	&"job_complete": preload("res://assets/audio/sfx/job_complete.wav"),
	&"pickup": preload("res://assets/audio/sfx/pickup.wav"),
	&"purchase": preload("res://assets/audio/sfx/purchase.wav"),
	&"sleep": preload("res://assets/audio/sfx/sleep.wav"),
}
const AMBIENCE := {
	&"shore": preload("res://assets/audio/ambience/shore.wav"),
	&"wind": preload("res://assets/audio/ambience/wind.wav"),
	&"rain": preload("res://assets/audio/ambience/rain.wav"),
}
const SETTINGS_PATH := "user://settings.cfg"

var volume: float = 0.8
var _ambience_map: AudioStreamPlayer
var _ambience_rain: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_index := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ambience_map = _make_player(-14.0)
	_ambience_rain = _make_player(-15.0)
	for _index in 4:
		_sfx_pool.append(_make_player(-8.0))
	_load_settings()

func _process(_delta: float) -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	if game_state == null:
		return
	var want: StringName = &"shore" if game_state.map_id == &"town" else &"wind"
	if _ambience_map.stream != AMBIENCE[want]:
		_ambience_map.stream = AMBIENCE[want]
		_ambience_map.play()
	elif not _ambience_map.playing:
		_ambience_map.play()
	var raining: bool = game_state.weather_id == &"rain"
	if raining and _ambience_rain.stream == null:
		_ambience_rain.stream = AMBIENCE[&"rain"]
		_ambience_rain.play()
	elif not raining and _ambience_rain.stream != null:
		_ambience_rain.stop()
		_ambience_rain.stream = null

func play_sfx(sfx_id: StringName) -> void:
	var stream: AudioStream = SFX.get(sfx_id)
	if stream == null:
		return
	var player := _sfx_pool[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_pool.size()
	player.stream = stream
	player.play()

func set_volume(value: float) -> void:
	volume = clampf(value, 0.0, 1.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.001)))
	_save_settings()

func _make_player(volume_db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.volume_db = volume_db
	add_child(player)
	return player

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		volume = clampf(float(config.get_value("audio", "volume", volume)), 0.0, 1.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.001)))

func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "volume", volume)
	config.save(SETTINGS_PATH)
