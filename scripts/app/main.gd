extends Node2D

@onready var title_screen: Control = $Interface/TitleScreen
@onready var pause_panel: Control = $Interface/PausePanel
@onready var pause_settings: Control = $Interface/PausePanel/SettingsPanel
@onready var continue_button: Button = $Interface/TitleScreen/Menu/ContinueButton
@onready var job_panel: Control = $Interface/JobBoardPanel
@onready var upgrade_panel: Control = $Interface/UpgradePanel
@onready var intro_panel: Control = $Interface/IntroPanel
@onready var _save_service: Variant = get_node_or_null("/root/SaveService")
@onready var _game_state: Variant = get_node_or_null("/root/GameState")
@onready var _scene_router: Variant = get_node_or_null("/root/SceneRouter")
@onready var _event_bus: Variant = get_node_or_null("/root/EventBus")

func _ready() -> void:
	pause_panel.hide()
	pause_settings.hide()
	_apply_ui_theme()
	if _save_service != null and _game_state != null:
		_save_service.load_game_state(_game_state)
	if _scene_router != null and _game_state != null:
		_scene_router.register_host(self)
		_scene_router.change_map(_game_state.map_id, _game_state.spawn_id)
	continue_button.disabled = _save_service == null or not _save_service.has_save()
	if _event_bus != null:
		_event_bus.job_board_opened.connect(_on_job_board_opened)
		_event_bus.upgrade_shop_opened.connect(_on_upgrade_shop_opened)
	job_panel.closed.connect(_on_job_panel_closed)
	upgrade_panel.closed.connect(_on_upgrade_panel_closed)
	intro_panel.closed.connect(_on_intro_closed)
	title_screen.show()
	$Interface/StatusHud.hide()
	$Interface/ObjectiveHud.hide()
	$Player.process_mode = Node.PROCESS_MODE_DISABLED

func _exit_tree() -> void:
	if _save_service != null and _game_state != null:
		_save_service.save_game_state(_game_state)

func _unhandled_input(event: InputEvent) -> void:
	if title_screen.visible:
		if event.is_action_pressed("ui_accept"):
			if continue_button.disabled:
				_start_new_game()
			else:
				_start_game()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause"):
		if job_panel.visible:
			_on_job_panel_closed()
		elif upgrade_panel.visible:
			_on_upgrade_panel_closed()
		else:
			_toggle_pause()
		get_viewport().set_input_as_handled()

func _toggle_pause() -> void:
	if _game_state == null:
		push_error("GameState autoload is unavailable; pause cannot be toggled.")
		return
	_set_paused(not _game_state.is_paused)

func _set_paused(value: bool) -> void:
	if _game_state == null:
		return
	_game_state.set_paused(value)
	pause_panel.visible = value
	if not value:
		pause_settings.hide()

func _start_game() -> void:
	title_screen.hide()
	$Interface/StatusHud.show()
	$Interface/ObjectiveHud.show()
	$Player.process_mode = Node.PROCESS_MODE_PAUSABLE

func _start_new_game() -> void:
	if _game_state != null:
		_game_state.reset_to_defaults()
		if _save_service != null:
			_save_service.save_game_state(_game_state)
		if _scene_router != null:
			_scene_router.change_map(_game_state.map_id, _game_state.spawn_id)
	title_screen.hide()
	intro_panel.show()

func _on_intro_closed() -> void:
	intro_panel.hide()
	_start_game()

func _apply_ui_theme() -> void:
	for button: Button in $Interface.find_children("*", "Button", true, true):
		UiTheme.apply_button_style(button)
	$Interface/TitleScreen/Settings/Panel.add_theme_stylebox_override("panel", UiTheme.panel_style())
	$Interface/PausePanel/Center/Panel.add_theme_stylebox_override("panel", UiTheme.panel_style())
	pause_settings.add_theme_stylebox_override("panel", UiTheme.panel_style())

func _on_job_board_opened() -> void:
	job_panel.show()
	$Player.process_mode = Node.PROCESS_MODE_DISABLED

func _on_job_panel_closed() -> void:
	job_panel.hide()
	if not title_screen.visible:
		$Player.process_mode = Node.PROCESS_MODE_PAUSABLE

func _on_upgrade_shop_opened() -> void:
	upgrade_panel.show()
	$Player.process_mode = Node.PROCESS_MODE_DISABLED

func _on_upgrade_panel_closed() -> void:
	upgrade_panel.hide()
	if not title_screen.visible:
		$Player.process_mode = Node.PROCESS_MODE_PAUSABLE

func _on_continue_pressed() -> void:
	_start_game()

func _on_new_game_pressed() -> void:
	_start_new_game()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_settings_button_pressed() -> void:
	$Interface/TitleScreen/Menu.hide()
	$Interface/TitleScreen/Settings.show()

func _on_settings_back_pressed() -> void:
	$Interface/TitleScreen/Settings.hide()
	$Interface/TitleScreen/Menu.show()

func _on_resume_pressed() -> void:
	_set_paused(false)

func _on_pause_settings_pressed() -> void:
	pause_settings.show()

func _on_pause_settings_back_pressed() -> void:
	pause_settings.hide()

func _on_save_quit_pressed() -> void:
	if _game_state != null:
		_game_state.set_paused(false)
		if _save_service != null:
			_save_service.save_game_state(_game_state)
	get_tree().quit()
