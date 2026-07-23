class_name UpgradeDefinition
extends Resource

## Authored, immutable home-improvement data. Owned flags live in GameState.
@export var id: StringName
@export var title: String
@export_multiline var description: String
@export var cost_money: int = 0
@export var cost_materials: Dictionary = {}
