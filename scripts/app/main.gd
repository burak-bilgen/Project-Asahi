extends Node2D

@onready var pause_panel: Control = $Interface/PausePanel
@onready var title_screen: Control = $Interface/TitleScreen

func _ready() -> void:
	pause_panel.hide()
	var save_service: Variant = get_node_or_null("/root/SaveService")
	var game_state: Variant = get_node_or_null("/root/GameState")
	if save_service != null and game_state != null:
		save_service.load_game_state(game_state)
	var scene_router: Variant = get_node_or_null("/root/SceneRouter")
	if scene_router != null and game_state != null:
		scene_router.register_host(self)
		scene_router.change_map(game_state.map_id, game_state.spawn_id)
	title_screen.show()
	$Player.process_mode = Node.PROCESS_MODE_DISABLED

func _exit_tree() -> void:
	var save_service: Variant = get_node_or_null("/root/SaveService")
	var game_state: Variant = get_node_or_null("/root/GameState")
	if save_service != null and game_state != null:
		save_service.save_game_state(game_state)

func _unhandled_input(event: InputEvent) -> void:
	if title_screen.visible and event.is_action_pressed("ui_accept"):
		_start_game()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("accept_job") and $Interface/JobBoardPanel.visible:
		var job_state: Variant = get_node_or_null("/root/GameState")
		if job_state != null:
			job_state.accept_delivery_job()
		$Interface/JobBoardPanel.hide()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause"):
		var game_state: Variant = get_node_or_null("/root/GameState")
		if game_state == null:
			push_error("GameState autoload is unavailable; pause cannot be toggled.")
			return
		game_state.set_paused(not game_state.is_paused)
		pause_panel.visible = game_state.is_paused
		get_viewport().set_input_as_handled()

func _start_game() -> void:
	title_screen.hide()
	$Player.process_mode = Node.PROCESS_MODE_PAUSABLE

func _on_start_button_pressed() -> void:
	_start_game()

func _on_settings_button_pressed() -> void:
	$Interface/TitleScreen/Menu.hide()
	$Interface/TitleScreen/Settings.show()

func _on_settings_back_pressed() -> void:
	$Interface/TitleScreen/Settings.hide()
	$Interface/TitleScreen/Menu.show()
