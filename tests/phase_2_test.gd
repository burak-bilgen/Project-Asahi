extends SceneTree

## Phase 2 verification: NPC schedules and talk, weather visuals, board
## rotation determinism, and three simulated days of state.
const MAIN_SCENE := preload("res://scenes/app/main.tscn")

func _initialize() -> void:
	create_timer(45.0).timeout.connect(_on_watchdog)
	var scene_router := _get_or_add("res://scripts/autoload/scene_router.gd", &"SceneRouter")
	var game_state := _get_or_add("res://scripts/autoload/game_state.gd", &"GameState")
	var job_system := _get_or_add("res://scripts/systems/jobs/job_system.gd", &"JobSystem")
	var time_system := _get_or_add("res://scripts/systems/time/time_system.gd", &"TimeSystem")

	var main := MAIN_SCENE.instantiate()
	root.add_child(main)
	await process_frame
	_press_start(main)
	game_state.reset_to_defaults()
	scene_router.change_map(&"town", &"home_road")
	game_state.time_minutes = 600
	await _settle(30)

	# NPCs follow their schedules.
	var npcs := main.get_node("MapContainer").get_child(0).get_node("NPCs")
	var merta := npcs.get_node("Merta") as NPC
	var otto := npcs.get_node("Otto") as NPC
	_expect(merta.visible and merta.data.display_name == "Merta", "Merta is present in town.")
	_expect(merta.global_position.distance_to(Vector2(230, 120)) < 48.0, "Merta minds the store in the morning.")
	_expect(otto.global_position.distance_to(Vector2(354, 286)) < 48.0, "Otto works the pier in the morning.")

	# Schedules move people: at 12:30 Pippa heads for the board.
	var pippa := npcs.get_node("Pippa") as NPC
	var before: float = pippa.global_position.distance_to(Vector2(366, 126))
	game_state.time_minutes = 750
	await _settle(90)
	_expect(pippa.global_position.distance_to(Vector2(366, 126)) < before, "Pippa walks to the board at midday.")

	# Talk stub shows a line.
	merta.show_line()
	await process_frame
	_expect(merta.get_node("Bubble").visible, "Talk shows a dialogue line.")

	# Weather: rain turns on the overlay; clear turns it off.
	game_state.weather_id = &"rain"
	await process_frame
	_expect(main.get_node("RainOverlay").visible, "Rain overlay shows in rain.")
	game_state.weather_id = &"clear"
	await process_frame
	_expect(not main.get_node("RainOverlay").visible, "Rain overlay hides when clear.")

	# Board rotation is deterministic within a day.
	game_state.reputation = 2
	var first: Array = job_system.get_available_jobs().map(func(job: JobDefinition) -> StringName: return job.id)
	var second: Array = job_system.get_available_jobs().map(func(job: JobDefinition) -> StringName: return job.id)
	_expect(first == second, "Board rotation is stable within a day.")
	_expect(first.has(&"harbor_supply_delivery"), "The reliable posting never rotates out.")
	_expect(first.size() <= 3, "The board shows at most three postings.")

	# Three simulated days of state staying coherent.
	for _day in 3:
		time_system.rollover()
	_expect(game_state.day == 4, "Three rollovers land on day four.")
	_expect(game_state.time_minutes == game_state.START_TIME_MINUTES, "Mornings start on time.")
	quit()

func _get_or_add(script_path: String, node_name: StringName) -> Node:
	var existing := root.get_node_or_null(NodePath(node_name))
	if existing != null:
		return existing
	var instance: Node = load(script_path).new()
	instance.name = node_name
	root.add_child(instance)
	return instance

func _press_start(main: Node2D) -> void:
	var event := InputEventAction.new()
	event.action = &"ui_accept"
	event.pressed = true
	main._unhandled_input(event)

func _settle(frames: int) -> void:
	for _index in frames:
		await physics_frame

func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	push_error("Phase 2 test failed: %s" % message)
	quit(1)

func _on_watchdog() -> void:
	push_error("Phase 2 test failed: watchdog timeout.")
	quit(1)
