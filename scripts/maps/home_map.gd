class_name HomeMap
extends Node2D

## Slice-1 foundation pass: a small but personal room — bed, entry, table,
## storage corner, and one empty upgrade zone. Furniture lives as Props nodes
## in the scene; this draws only floor, walls, and flat decoration.
const TEX_FLOOR := preload("res://assets/art/tiles/wood_floor.png")
const TEX_WALL := preload("res://assets/art/tiles/wall_timber.png")

const UPGRADE_ZONE := Rect2(384, 220, 80, 76)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("1a222b"))
	draw_texture_rect(TEX_WALL, Rect2(152, 40, 336, 280), true)
	draw_texture_rect(TEX_FLOOR, Rect2(164, 52, 312, 256), true)
	# Worn rug between bed and table.
	draw_rect(Rect2(220, 200, 80, 60), Color("7e4a44"))
	draw_rect(Rect2(220, 200, 80, 60), Color("633a36"), false, 3.0)
	# South-wall doorway and entry mat.
	draw_rect(Rect2(296, 308, 48, 12), Color("2c211a"))
	draw_rect(Rect2(292, 306, 4, 16), Color("54402c"))
	draw_rect(Rect2(344, 306, 4, 16), Color("54402c"))
	draw_rect(Rect2(300, 288, 40, 18), Color("8a6f4a"))
	# Empty upgrade zone: bare boards marked with a taped outline.
	draw_rect(UPGRADE_ZONE, Color(1, 1, 1, 0.08))
	_draw_dashed_outline(UPGRADE_ZONE, Color("e0d3a8"))

func _draw_dashed_outline(rect: Rect2, color: Color) -> void:
	_dash(rect.position, Vector2(rect.end.x, rect.position.y), color)
	_dash(Vector2(rect.end.x, rect.position.y), rect.end, color)
	_dash(rect.end, Vector2(rect.position.x, rect.end.y), color)
	_dash(Vector2(rect.position.x, rect.end.y), rect.position, color)

func _dash(from: Vector2, to: Vector2, color: Color) -> void:
	var length := from.distance_to(to)
	var direction := (to - from) / length
	var cursor := 0.0
	while cursor < length:
		var dash_end := minf(cursor + 6.0, length)
		draw_line(from + direction * cursor, from + direction * dash_end, color, 1.5)
		cursor += 10.0
