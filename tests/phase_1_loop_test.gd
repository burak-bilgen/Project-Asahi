extends SceneTree

## Phase 1 loop verification: job accept/cancel flow, delivery objectives,
## rewards, and save/load of the new state shape.
const MAIN_SCENE := preload("res://scenes/app/main.tscn")

func _initialize() -> void:
	create_timer(30.0).timeout.connect(_on_watchdog)
	var scene_router := _get_or_add("res://scripts/autoload/scene_router.gd", &"SceneRouter")
	var game_state := _get_or_add("res://scripts/autoload/game_state.gd", &"GameState")
	var job_system := _get_or_add("res://scripts/systems/jobs/job_system.gd", &"JobSystem")
	var upgrade_system := _get_or_add("res://scripts/systems/progression/upgrade_system.gd", &"UpgradeSystem")
	var save_service := _get_or_add("res://scripts/autoload/save_service.gd", &"SaveService")

	var main := MAIN_SCENE.instantiate()
	root.add_child(main)
	await process_frame

	_press_start(main)
	game_state.reset_to_defaults()
	scene_router.change_map(&"town", &"home_road")
	await process_frame

	# Accept flow.
	_expect(job_system.get_available_jobs().size() == 2, "Two eligible jobs are posted on day one.")
	_expect(job_system.get_available_jobs().all(func(job: JobDefinition) -> bool: return job.min_reputation == 0), "Reputation-gated job stays hidden at zero reputation.")
	_expect(job_system.accept_job(&"harbor_supply_delivery"), "Job accepts.")
	_expect(not job_system.accept_job(&"harbor_supply_delivery"), "Second accept is refused.")
	_expect(job_system.get_available_jobs().all(func(job: JobDefinition) -> bool: return job.id != &"harbor_supply_delivery"), "Active job leaves the board.")
	_expect(job_system.get_objective_text().contains("Pick up"), "First objective asks for pickup.")

	# Collect objective advances through the map-side point.
	var town := main.get_node("MapContainer").get_child(0)
	var parcel := town.get_node_or_null("Interactables/ParcelPoint")
	_expect(parcel != null, "Parcel point exists in town.")
	parcel.interact()
	_expect(game_state.job_objective_index == 1, "Collect advances the objective.")
	_expect(job_system.is_carrying(), "Player carries the parcel.")

	# Deliver objective completes with rewards.
	var dropoff := town.get_node_or_null("Interactables/HarborDropoff")
	_expect(dropoff != null, "Harbor dropoff exists in town.")
	dropoff.interact()
	_expect(game_state.active_job_id == &"", "Job completes and clears.")
	_expect(game_state.money == 70, "Reward pays out ($45 + $25).")
	_expect(game_state.reputation == 1, "Reputation grows.")
	_expect(job_system.get_available_jobs().any(func(job: JobDefinition) -> bool: return job.id == &"dock_light_repair"), "Reputation 1 unlocks the repair job.")
	_expect(not job_system.is_carrying(), "Parcel is handed over.")

	# Cancel flow.
	_expect(job_system.accept_job(&"harbor_supply_delivery"), "Job can be re-accepted.")
	_expect(job_system.cancel_job(), "Job cancels.")
	_expect(game_state.active_job_id == &"" and game_state.job_objective_index == 0, "Cancel clears progress.")
	_expect(game_state.money == 70, "Cancel keeps earned money.")

	# Save/load with the new state shape.
	_expect(job_system.accept_job(&"harbor_supply_delivery"), "Job accepted for save check.")
	_expect(save_service.save_game_state(game_state), "Save succeeds.")
	game_state.money = 1
	game_state.reputation = 0
	game_state.active_job_id = &""
	_expect(save_service.load_game_state(game_state), "Load succeeds.")
	_expect(game_state.money == 70, "Money survives save/load.")
	_expect(game_state.reputation == 1, "Reputation survives save/load.")
	_expect(game_state.active_job_id == &"harbor_supply_delivery", "Active job survives save/load.")
	_expect(game_state.job_objective_index == 0, "Objective index survives save/load.")

	# Upgrade purchase flow (loaded state: money $70, job active).
	_expect(upgrade_system.get_definitions().size() == 3, "Three upgrades are defined.")
	_expect(upgrade_system.can_purchase(&"workbench"), "Workbench is affordable after one job.")
	_expect(upgrade_system.purchase(&"workbench"), "Purchase succeeds.")
	_expect(game_state.money == 40, "Cost is deducted ($70 - $30).")
	_expect(upgrade_system.is_purchased(&"workbench"), "Upgrade is owned.")
	_expect(not upgrade_system.purchase(&"workbench"), "Second purchase is refused.")
	_expect(save_service.save_game_state(game_state), "Save with upgrade succeeds.")
	game_state.purchased_upgrades.clear()
	_expect(save_service.load_game_state(game_state), "Load with upgrade succeeds.")
	_expect(game_state.purchased_upgrades.has(&"workbench"), "Upgrade survives save/load.")

	# Material-gated upgrade.
	game_state.money = 50
	_expect(not upgrade_system.can_purchase(&"heater"), "Stove needs wood first.")
	game_state.materials[&"wood"] = 2
	_expect(upgrade_system.purchase(&"heater"), "Stove purchase succeeds.")
	_expect(game_state.materials[&"wood"] == 1, "Wood is spent.")
	_expect(game_state.money == 5, "Money is spent.")

	# Day closure: rollover advances day, resets time, re-rolls weather, saves.
	var time_system := _get_or_add("res://scripts/systems/time/time_system.gd", &"TimeSystem")
	var day_before: int = game_state.day
	game_state.money = 12
	time_system.rollover()
	_expect(game_state.day == day_before + 1, "Rollover advances the day.")
	_expect(game_state.time_minutes == game_state.START_TIME_MINUTES, "Rollover resets the clock.")
	_expect([&"clear", &"cloudy", &"rain"].has(game_state.weather_id), "Rollover picks a known weather.")
	_expect(game_state.map_id == &"home" and game_state.spawn_id == &"bedside", "Rollover returns home to the bedside.")
	_expect(save_service.load_game_state(game_state), "Save written by rollover loads.")
	_expect(game_state.day == day_before + 1, "Day survives save/load.")
	_expect(game_state.money == 12, "Money survives the night.")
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

func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	push_error("Phase 1 loop test failed: %s" % message)
	quit(1)

func _on_watchdog() -> void:
	push_error("Phase 1 loop test failed: watchdog timeout.")
	quit(1)
