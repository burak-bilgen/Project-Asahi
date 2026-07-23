class_name PlayerAnimator
extends AnimatedSprite2D

## Builds walk animations from a generated character sheet and follows
## movement state. Rows: down, up, left; right is the flipped left row.
const SHEET := preload("res://assets/art/characters/player_sheet.png")
const CELL := Vector2(20, 28)
const ROWS: Array[StringName] = [&"down", &"up", &"left"]

## NPCs reuse the same builder with their own palette-swapped sheet.
@export var sheet: Texture2D:
	set(value):
		sheet = value
		if is_node_ready():
			_build()

func _ready() -> void:
	_build()

func _build() -> void:
	var source: Texture2D = sheet if sheet != null else SHEET
	var frames := SpriteFrames.new()
	for row_index in ROWS.size():
		var anim := ROWS[row_index]
		frames.add_animation(anim)
		frames.set_animation_loop(anim, true)
		frames.set_animation_speed(anim, 6.0)
		for col in 3:
			var region := AtlasTexture.new()
			region.atlas = source
			region.region = Rect2(col * CELL.x, row_index * CELL.y, CELL.x, CELL.y)
			frames.add_frame(anim, region)
	sprite_frames = frames
	animation = &"down"
	frame = 0

func set_motion(facing: Vector2, moving: bool) -> void:
	var anim := &"down"
	flip_h = false
	if facing.y < 0.0:
		anim = &"up"
	elif facing.x != 0.0:
		anim = &"left"
		flip_h = facing.x > 0.0
	if animation != anim:
		animation = anim
	if moving:
		if not is_playing():
			play()
	else:
		stop()
		frame = 0
