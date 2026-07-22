class_name DebugOverlay
extends CanvasLayer

@onready var label: Label = $Panel/Label
@export var player_path: NodePath

func _process(_delta: float) -> void:
	var player := get_node_or_null(player_path) as Node2D
	if player == null:
		label.text = "DEBUG\nPlayer: unavailable\nFPS: %d" % Engine.get_frames_per_second()
		return
	label.text = "DEBUG\nPlayer: (%.0f, %.0f)\nFPS: %d" % [player.position.x, player.position.y, Engine.get_frames_per_second()]
