extends Node

## Authoritative runtime state. Values here are serializable, never scene nodes.
const START_TIME_MINUTES := 8 * 60
const MINUTES_PER_REAL_SECOND := 2.0
const DAY_NAMES := ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]

var is_paused: bool = false
var day: int = 1
var time_minutes: int = START_TIME_MINUTES
var weather_id: StringName = &"clear"
var map_id: StringName = &"home"
var spawn_id: StringName = &"bedroom_door"
var money: int = 45
var active_job_id: StringName = &""
var _time_remainder: float = 0.0

func _process(delta: float) -> void:
	_time_remainder += delta * MINUTES_PER_REAL_SECOND
	var elapsed_minutes := floori(_time_remainder)
	if elapsed_minutes <= 0:
		return
	_time_remainder -= elapsed_minutes
	time_minutes = (time_minutes + elapsed_minutes) % (24 * 60)

func reset_to_defaults() -> void:
	day = 1
	time_minutes = START_TIME_MINUTES
	weather_id = &"clear"
	map_id = &"home"
	spawn_id = &"bedroom_door"
	money = 45
	active_job_id = &""
	_time_remainder = 0.0

func get_day_name() -> String:
	return DAY_NAMES[(day - 1) % DAY_NAMES.size()]

func get_time_text() -> String:
	var hour := floori(time_minutes / 60.0)
	var suffix := "AM" if hour < 12 else "PM"
	var hour12: int = hour % 12
	if hour12 == 0:
		hour12 = 12
	return "%d:%02d %s" % [hour12, time_minutes % 60, suffix]

func set_paused(value: bool) -> void:
	if is_paused == value:
		return
	is_paused = value
	get_tree().paused = value

func accept_delivery_job() -> void:
	if active_job_id != &"":
		return
	active_job_id = &"harbor_supply_delivery"
	# Defensive lookup keeps this script loadable without autoloads (tests).
	var event_bus: Variant = get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.job_accepted.emit(active_job_id)

func get_objective_text() -> String:
	if active_job_id == &"harbor_supply_delivery":
		return "Deliver supplies to the harbor shed"
	return "Visit the job board"

func to_save_data() -> Dictionary:
	return {
		"day": day,
		"time_minutes": time_minutes,
		"weather_id": String(weather_id),
		"map_id": String(map_id),
		"spawn_id": String(spawn_id),
		"money": money,
		"active_job_id": String(active_job_id),
	}

func apply_save_data(data: Dictionary) -> void:
	day = maxi(1, int(data.get("day", day)))
	time_minutes = clampi(int(data.get("time_minutes", time_minutes)), 0, (24 * 60) - 1)
	weather_id = StringName(data.get("weather_id", weather_id))
	map_id = StringName(data.get("map_id", map_id))
	spawn_id = StringName(data.get("spawn_id", spawn_id))
	money = maxi(0, int(data.get("money", money)))
	active_job_id = StringName(data.get("active_job_id", active_job_id))
