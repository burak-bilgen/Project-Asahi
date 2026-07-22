extends SceneTree

## Phase 1 slice-1 verification: composed maps, walkable bounds, spawn flow.
const MAIN_SCENE := preload("res://scenes/app/main.tscn")

func _initialize() -> void:
	create_timer(30.0).timeout.connect(_on_watchdog)
	var scene_router := _get_or_add("res://scripts/autoload/scene_router.gd", &"SceneRouter")
	_get_or_add("res://scripts/autoload/game_state.gd", &"GameState")

	var main := MAIN_SCENE.instantiate()
	root.add_child(main)
	await process_frame

	var start_event := InputEventAction.new()
	start_event.action = &"ui_accept"
	start_event.pressed = true
	main._unhandled_input(start_event)

	# Force a deterministic start regardless of any saved state.
	scene_router.change_map(&"home", &"bedroom_door")
	await process_frame

	var player := main.get_node("Player") as PlayerController
	var map_container := main.get_node("MapContainer")
	_expect(map_container.get_child_count() == 1, "Exactly one map is loaded.")
	var home := map_container.get_child(0)
	_expect(home.get_node_or_null("MapBounds") != null, "Home map provides MapBounds.")
	_expect(player.global_position == Vector2(330, 250), "Player spawns at the home door.")
	_expect(player.walkable_bounds == Rect2(164, 52, 312, 256), "Home bounds reach the player clamp.")
	_expect(home.get_node_or_null("Props/Bed") != null, "Home has the bed prop.")
	_expect(home.get_node_or_null("Props/StorageCrates") != null, "Home has the storage corner.")
	_expect(home.get_node_or_null("Props/DiningTable") != null, "Home has the table.")
	_expect(home.get_node_or_null("Props/UpgradeZone") != null, "Home keeps an empty upgrade zone.")

	_expect(scene_router.change_map(&"town", &"home_road"), "Router reaches the town.")
	await process_frame
	_expect(map_container.get_child_count() == 1, "Old map is freed on transition.")
	var town := map_container.get_child(0)
	_expect(player.global_position == Vector2(95, 148), "Player spawns at the town doorstep.")
	_expect(player.walkable_bounds == Rect2(16, 112, 608, 192), "Town bounds reach the player clamp.")
	_expect(town.get_node_or_null("Interactables/JobBoard") != null, "Town keeps the job board.")
	_expect(town.get_node_or_null("Interactables/ExitToHome") != null, "Town doorstep returns home.")
	_expect(town.get_node_or_null("SpawnPoints/pier") != null, "Town marks the pier.")

	await _verify_bounds(player)
	_expect(scene_router.change_map(&"home", &"bedside"), "Router returns home at bedside.")
	await process_frame
	_expect(player.global_position == Vector2(258, 254), "Bedside spawn resolves.")
	quit()

func _get_or_add(script_path: String, node_name: StringName) -> Node:
	# Autoload nodes may already exist depending on how the tree was started.
	var existing := root.get_node_or_null(NodePath(node_name))
	if existing != null:
		return existing
	var instance: Node = load(script_path).new()
	instance.name = node_name
	root.add_child(instance)
	return instance

func _verify_bounds(player: PlayerController) -> void:
	player.global_position = Vector2(600, 250)
	Input.action_press("move_right")
	for _frame in 10:
		await physics_frame
	Input.action_release("move_right")
	_expect(player.global_position.x < 624.0, "East water edge holds.")
	player.global_position = Vector2(346, 150)
	Input.action_press("move_up")
	for _frame in 10:
		await physics_frame
	Input.action_release("move_up")
	_expect(player.global_position.y >= 112.0, "Storefront line holds.")

func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	push_error("Phase 1 world test failed: %s" % message)
	quit(1)

func _on_watchdog() -> void:
	push_error("Phase 1 world test failed: watchdog timeout.")
	quit(1)
