class_name PlayerController
extends CharacterBody2D

@export var move_speed: float = 120.0

## Last-resort containment injected by SceneRouter from the active map's
## MapBounds; the default only keeps the player on screen.
var walkable_bounds := Rect2(25, 25, 590, 310)
var _facing := Vector2.DOWN
var _step_timer := 0.0

@onready var _animator: PlayerAnimator = $Animator

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction != Vector2.ZERO:
		_facing = _cardinal(direction)
		_step_timer += delta
		if _step_timer >= 0.34:
			_step_timer = 0.0
			_play_sfx(&"footstep")
	else:
		_step_timer = 0.2
	_animator.set_motion(_facing, direction != Vector2.ZERO)
	velocity = direction * move_speed
	move_and_slide()
	global_position = global_position.clamp(walkable_bounds.position, walkable_bounds.end)

func _play_sfx(sfx_id: StringName) -> void:
	var audio_service: Variant = get_node_or_null("/root/AudioService")
	if audio_service != null:
		audio_service.play_sfx(sfx_id)

func _cardinal(direction: Vector2) -> Vector2:
	if absf(direction.x) > absf(direction.y):
		return Vector2(signf(direction.x), 0.0)
	return Vector2(0.0, signf(direction.y))
