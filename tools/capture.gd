extends SceneTree

## Development capture: boots the game and saves screenshots to tools/captures/.
## Must run WITHOUT --headless (rendering required): godot -s res://tools/capture.gd
const MAIN_SCENE := preload("res://scenes/app/main.tscn")
const OUT_DIR := "res://tools/captures/"

var _main: Node2D
var _router: Node
var _state: Node

func _initialize() -> void:
	_router = _get_or_add("res://scripts/autoload/scene_router.gd", &"SceneRouter")
	_state = _get_or_add("res://scripts/autoload/game_state.gd", &"GameState")
	_main = MAIN_SCENE.instantiate()
	root.add_child(_main)
	await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

	await _capture("title")
	# New-game path shows the onboarding card first.
	_main._start_new_game()
	await _settle(4)
	await _capture("intro")
	_main._on_intro_closed()
	# Deterministic capture state regardless of any save file.
	var job_system := _get_or_add("res://scripts/systems/jobs/job_system.gd", &"JobSystem")
	_state.reset_to_defaults()
	job_system.cancel_job()
	_state.time_minutes = 600
	_router.change_map(&"home", &"bedroom_door")
	await _settle()
	await _capture("home_day")
	# Buy the workbench for the before/after check.
	var upgrade_system := _get_or_add("res://scripts/systems/progression/upgrade_system.gd", &"UpgradeSystem")
	_state.money = 70
	upgrade_system.purchase(&"workbench")
	await _settle(4)
	await _capture("home_upgraded")
	_router.change_map(&"town", &"home_road")
	await _settle()
	await _capture("town_day")
	_main._on_job_board_opened()
	await _settle(8)
	await _capture("job_panel")
	job_system.accept_job(&"harbor_supply_delivery")
	await _settle(8)
	await _capture("town_job_active")
	# Rainy midday with townspeople about.
	job_system.cancel_job()
	_state.weather_id = &"rain"
	_state.time_minutes = 750
	await _settle(30)
	await _capture("town_rain")
	_state.weather_id = &"clear"
	_state.time_minutes = 1110
	await _settle()
	await _capture("town_sunset")
	_state.time_minutes = 1320
	await _settle()
	await _capture("town_night")
	quit()

func _get_or_add(script_path: String, node_name: StringName) -> Node:
	var existing := root.get_node_or_null(NodePath(node_name))
	if existing != null:
		return existing
	var instance: Node = load(script_path).new()
	instance.name = node_name
	root.add_child(instance)
	return instance

func _press_start() -> void:
	var event := InputEventAction.new()
	event.action = &"ui_accept"
	event.pressed = true
	_main._unhandled_input(event)

func _settle(frames: int = 30) -> void:
	for _index in frames:
		await process_frame

func _capture(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(OUT_DIR + file_name + ".png")
	print("captured " + file_name)
