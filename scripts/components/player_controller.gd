class_name PlayerController
extends CharacterBody2D

@export var move_speed: float = 120.0

## Last-resort containment injected by SceneRouter from the active map's
## MapBounds; the default only keeps the player on screen.
var walkable_bounds := Rect2(25, 25, 590, 310)

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * move_speed
	move_and_slide()
	global_position = global_position.clamp(walkable_bounds.position, walkable_bounds.end)
