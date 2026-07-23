extends Node

## JobSystem autoload: owns JobDefinitions (static data) and drives the active
## job's objective sequence. Runtime progress stays serializable in GameState.
var _definitions: Dictionary = {}

func _ready() -> void:
	_load_definitions()

const MAX_DAILY_JOBS := 3

func get_available_jobs() -> Array[JobDefinition]:
	var reliable: Array[JobDefinition] = []
	var rotating: Array[JobDefinition] = []
	var game_state := _state()
	for definition: JobDefinition in _definitions.values():
		if game_state != null and definition.id == game_state.active_job_id:
			continue
		if game_state != null and definition.min_reputation > game_state.reputation:
			continue
		if definition.always_available:
			reliable.append(definition)
		else:
			rotating.append(definition)
	# The daily rotation is deterministic per day, so reloads don't reshuffle.
	var day: int = game_state.day if game_state != null else 1
	var rng := RandomNumberGenerator.new()
	rng.seed = day * 7919
	_shuffle_seeded(rotating, rng)
	var result := reliable
	for definition in rotating:
		if result.size() >= MAX_DAILY_JOBS:
			break
		result.append(definition)
	return result

func get_definition(job_id: StringName) -> JobDefinition:
	return _definitions.get(job_id)

func get_active_definition() -> JobDefinition:
	var game_state := _state()
	if game_state == null or game_state.active_job_id == &"":
		return null
	return _definitions.get(game_state.active_job_id)

func get_current_objective() -> JobObjectiveDefinition:
	var definition := get_active_definition()
	var game_state := _state()
	if definition == null or game_state == null:
		return null
	if game_state.job_objective_index >= definition.objectives.size():
		return null
	return definition.objectives[game_state.job_objective_index]

func get_objective_text() -> String:
	var objective := get_current_objective()
	if objective != null:
		return objective.text
	return "Visit the job board"

func is_carrying() -> bool:
	var objective := get_current_objective()
	return objective != null and objective.type == &"deliver"

func is_current_target(target_id: StringName) -> bool:
	var game_state := _state()
	var objective := get_current_objective()
	if game_state == null or objective == null:
		return false
	return objective.target_id == target_id and objective.map_id == game_state.map_id

func accept_job(job_id: StringName) -> bool:
	var game_state := _state()
	var definition: JobDefinition = _definitions.get(job_id)
	if game_state == null or definition == null:
		return false
	if game_state.active_job_id != &"" or definition.min_reputation > game_state.reputation:
		return false
	game_state.active_job_id = job_id
	game_state.job_objective_index = 0
	_sfx(&"ui_confirm")
	var event_bus := _bus()
	if event_bus != null:
		event_bus.job_accepted.emit(job_id)
	return true

func cancel_job() -> bool:
	var game_state := _state()
	if game_state == null or game_state.active_job_id == &"":
		return false
	var job_id: StringName = game_state.active_job_id
	game_state.active_job_id = &""
	game_state.job_objective_index = 0
	_sfx(&"ui_confirm")
	var event_bus := _bus()
	if event_bus != null:
		event_bus.job_cancelled.emit(job_id)
	return true

func try_advance(target_id: StringName) -> bool:
	if not is_current_target(target_id):
		return false
	var game_state := _state()
	var definition := get_active_definition()
	game_state.job_objective_index += 1
	if game_state.job_objective_index >= definition.objectives.size():
		_complete_job(definition)
	else:
		_sfx(&"pickup")
	return true

func _complete_job(definition: JobDefinition) -> void:
	var game_state := _state()
	game_state.money += definition.reward_money
	game_state.reputation += definition.reward_reputation
	for key: Variant in definition.reward_materials:
		var material := StringName(key)
		game_state.materials[material] = int(game_state.materials.get(material, 0)) + int(definition.reward_materials[key])
	var job_id: StringName = game_state.active_job_id
	game_state.active_job_id = &""
	game_state.job_objective_index = 0
	_sfx(&"job_complete")
	var event_bus := _bus()
	if event_bus != null:
		event_bus.money_changed.emit(game_state.money, definition.reward_money)
		event_bus.job_completed.emit(job_id)

func _shuffle_seeded(array: Array[JobDefinition], rng: RandomNumberGenerator) -> void:
	for index in range(array.size() - 1, 0, -1):
		var swap := rng.randi_range(0, index)
		var temp := array[index]
		array[index] = array[swap]
		array[swap] = temp

func _load_definitions() -> void:
	var directory := DirAccess.open("res://data/jobs")
	if directory == null:
		push_error("JobSystem: data/jobs directory is missing.")
		return
	for file_name in directory.get_files():
		if not file_name.ends_with(".tres"):
			continue
		var definition := ResourceLoader.load("res://data/jobs/" + file_name) as JobDefinition
		if definition != null:
			_definitions[definition.id] = definition

func _state() -> Node:
	return get_node_or_null("/root/GameState")

func _bus() -> Node:
	return get_node_or_null("/root/EventBus")

func _sfx(sfx_id: StringName) -> void:
	var audio_service: Variant = get_node_or_null("/root/AudioService")
	if audio_service != null:
		audio_service.play_sfx(sfx_id)
