class_name MapBounds
extends StaticBody2D

## Single source of truth for a map's walkable area. The solid perimeter is
## generated from walkable_rect, and SceneRouter feeds the same rect to the
## player as a last-resort clamp.
@export var walkable_rect := Rect2(16, 16, 608, 328)
@export var wall_thickness := 16.0

func _ready() -> void:
	_build_perimeter()

func _build_perimeter() -> void:
	var rect := walkable_rect
	var thickness := wall_thickness
	var span := rect.size.x + thickness * 2.0
	_add_wall(Rect2(rect.position.x - thickness, rect.position.y - thickness, span, thickness))
	_add_wall(Rect2(rect.position.x - thickness, rect.end.y, span, thickness))
	_add_wall(Rect2(rect.position.x - thickness, rect.position.y, thickness, rect.size.y))
	_add_wall(Rect2(rect.end.x, rect.position.y, thickness, rect.size.y))

func _add_wall(rect: Rect2) -> void:
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = rect.get_center()
	add_child(collision)
