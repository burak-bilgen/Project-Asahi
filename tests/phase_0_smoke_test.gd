extends SceneTree

const MAIN_SCENE := preload("res://scenes/app/main.tscn")

func _initialize() -> void:
	var game_state := preload("res://scripts/autoload/game_state.gd").new()
	game_state.name = &"GameState"
	game_state.map_id = &"town"
	game_state.spawn_id = &"home_road"
	root.add_child(game_state)
	var scene_router := preload("res://scripts/autoload/scene_router.gd").new()
	scene_router.name = &"SceneRouter"
	root.add_child(scene_router)

	var main := MAIN_SCENE.instantiate()
	root.add_child(main)
	await process_frame

	# The title screen holds the player disabled until the game starts.
	var start_event := InputEventAction.new()
	start_event.action = &"ui_accept"
	start_event.pressed = true
	main._unhandled_input(start_event)
	_expect(not main.get_node("Interface/TitleScreen").visible, "Title screen dismisses on ui_accept.")

	var player := main.get_node("Player") as CharacterBody2D
	_expect(player != null, "Player is present in the main scene.")
	await _verify_movement(player)
	await _verify_boundary_collision(player)
	await _verify_pause(main, player)
	quit()

func _verify_movement(player: CharacterBody2D) -> void:
	var start_x := player.position.x
	Input.action_press("move_right")
	await physics_frame
	await physics_frame
	Input.action_release("move_right")
	_expect(player.position.x > start_x, "Player moves when move_right is pressed.")

func _verify_boundary_collision(player: CharacterBody2D) -> void:
	player.position = Vector2(600, 180)
	Input.action_press("move_right")
	for _frame in 10:
		await physics_frame
	Input.action_release("move_right")
	_expect(player.position.x <= 616.1, "Player cannot pass the right map boundary.")

func _verify_pause(main: Node2D, player: CharacterBody2D) -> void:
	var pause_event := InputEventAction.new()
	pause_event.action = &"pause"
	pause_event.pressed = true
	main._unhandled_input(pause_event)
	_expect(paused, "Pause action pauses the scene tree.")
	_expect(main.get_node("Interface/PausePanel").visible, "Pause panel is shown.")

	var paused_position := player.position
	Input.action_press("move_left")
	await physics_frame
	Input.action_release("move_left")
	_expect(player.position == paused_position, "Player movement stops while paused.")

	main._unhandled_input(pause_event)
	_expect(not paused, "Pause action resumes the scene tree.")

func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	push_error("Phase 0 smoke test failed: %s" % message)
	quit(1)
