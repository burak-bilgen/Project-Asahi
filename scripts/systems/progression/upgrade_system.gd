extends Node

## UpgradeSystem autoload: home-improvement definitions and purchase rules.
## Owned flags stay serializable in GameState.
var _definitions: Dictionary = {}

func _ready() -> void:
	_load_definitions()

func get_definitions() -> Array[UpgradeDefinition]:
	var result: Array[UpgradeDefinition] = []
	for definition: UpgradeDefinition in _definitions.values():
		result.append(definition)
	return result

func get_definition(upgrade_id: StringName) -> UpgradeDefinition:
	return _definitions.get(upgrade_id)

func is_purchased(upgrade_id: StringName) -> bool:
	var game_state := _state()
	return game_state != null and game_state.purchased_upgrades.has(upgrade_id)

func can_purchase(upgrade_id: StringName) -> bool:
	var game_state := _state()
	var definition := get_definition(upgrade_id)
	if game_state == null or definition == null or is_purchased(upgrade_id):
		return false
	if game_state.money < definition.cost_money:
		return false
	for key: Variant in definition.cost_materials:
		if int(game_state.materials.get(StringName(key), 0)) < int(definition.cost_materials[key]):
			return false
	return true

func purchase(upgrade_id: StringName) -> bool:
	if not can_purchase(upgrade_id):
		return false
	var game_state := _state()
	var definition := get_definition(upgrade_id)
	game_state.money -= definition.cost_money
	for key: Variant in definition.cost_materials:
		var material := StringName(key)
		game_state.materials[material] = int(game_state.materials.get(material, 0)) - int(definition.cost_materials[key])
	game_state.purchased_upgrades.append(upgrade_id)
	var audio_service: Variant = get_node_or_null("/root/AudioService")
	if audio_service != null:
		audio_service.play_sfx(&"purchase")
	var event_bus := _bus()
	if event_bus != null:
		event_bus.money_changed.emit(game_state.money, -definition.cost_money)
		event_bus.upgrade_purchased.emit(upgrade_id)
	return true

func _load_definitions() -> void:
	var directory := DirAccess.open("res://data/upgrades")
	if directory == null:
		push_error("UpgradeSystem: data/upgrades directory is missing.")
		return
	for file_name in directory.get_files():
		if not file_name.ends_with(".tres"):
			continue
		var definition := ResourceLoader.load("res://data/upgrades/" + file_name) as UpgradeDefinition
		if definition != null:
			_definitions[definition.id] = definition

func _state() -> Node:
	return get_node_or_null("/root/GameState")

func _bus() -> Node:
	return get_node_or_null("/root/EventBus")
