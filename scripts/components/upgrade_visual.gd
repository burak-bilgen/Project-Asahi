class_name UpgradeVisual
extends Node2D

## Shows itself once its upgrade is owned; that is the whole before/after story.
@export var upgrade_id: StringName

func _process(_delta: float) -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	var owned: bool = game_state != null and game_state.purchased_upgrades.has(upgrade_id)
	if visible != owned:
		visible = owned
