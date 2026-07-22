class_name PlayerController
extends CharacterBody2D

@export var move_speed: float = 120.0

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * move_speed
	move_and_slide()
	global_position = global_position.clamp(Vector2(25, 25), Vector2(615, 335))
