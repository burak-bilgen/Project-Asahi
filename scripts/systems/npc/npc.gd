class_name NPC
extends CharacterBody2D

## Schedule-driven townsperson: stands where the day says, walks there openly,
## and offers one small line when talked to. Falls back to idle, never blocks.
@export var data: NPCData
@export var move_speed := 52.0

var _facing := Vector2.DOWN
var _talk_count := 0
var _bubble_tween: Tween

@onready var _animator: PlayerAnimator = $Animator
@onready var _bubble: Label = $Bubble

func _ready() -> void:
	if data != null and data.sheet != null:
		_animator.sheet = data.sheet
	_bubble.hide()
	_snap_to_schedule()

func _physics_process(_delta: float) -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	if data == null or game_state == null:
		return
	var block := _current_block(game_state.time_minutes)
	if block == null or block.map_id != game_state.map_id:
		if visible:
			visible = false
			_animator.set_motion(_facing, false)
		return
	visible = true
	var point := _point(block.point_id)
	if point == null:
		_animator.set_motion(_facing, false)
		return
	var offset: Vector2 = point.global_position - global_position
	if offset.length() > 4.0:
		var direction := offset.normalized()
		velocity = direction * move_speed
		move_and_slide()
		_facing = _cardinal(direction)
		_animator.set_motion(_facing, true)
	else:
		velocity = Vector2.ZERO
		_animator.set_motion(_facing, false)

func show_line() -> void:
	if data == null or data.lines.is_empty():
		return
	var game_state: Variant = get_node_or_null("/root/GameState")
	var day: int = game_state.day if game_state != null else 1
	_bubble.text = data.lines[(_talk_count + day) % data.lines.size()]
	_talk_count += 1
	_bubble.show()
	if _bubble_tween != null and _bubble_tween.is_running():
		_bubble_tween.kill()
	_bubble_tween = create_tween()
	_bubble_tween.tween_interval(2.8)
	_bubble_tween.tween_callback(_bubble.hide)

func _current_block(minutes: int) -> NPCScheduleBlock:
	for block in data.schedule:
		if block.start_minute <= block.end_minute:
			if minutes >= block.start_minute and minutes < block.end_minute:
				return block
		elif minutes >= block.start_minute or minutes < block.end_minute:
			return block
	return null

func _point(point_id: StringName) -> Marker2D:
	if get_parent() == null:
		return null
	return get_parent().get_node_or_null("Points/%s" % point_id) as Marker2D

func _snap_to_schedule() -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	if game_state == null:
		return
	var block := _current_block(game_state.time_minutes)
	if block == null:
		return
	var point := _point(block.point_id)
	if point != null:
		global_position = point.global_position

func _cardinal(direction: Vector2) -> Vector2:
	if absf(direction.x) > absf(direction.y):
		return Vector2(signf(direction.x), 0.0)
	return Vector2(0.0, signf(direction.y))
