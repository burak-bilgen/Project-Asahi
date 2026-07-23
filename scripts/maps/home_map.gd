class_name HomeMap
extends Node2D

## Slice-1 foundation pass: a small but personal room — bed, entry, table,
## storage corner, and one empty upgrade zone. Furniture lives as Props nodes
## in the scene; this draws only floor, walls, and flat decoration.
const TEX_FLOOR := preload("res://assets/art/tiles/wood_floor.png")
const TEX_WALL := preload("res://assets/art/tiles/wall_timber.png")

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("1a222b"))
	draw_texture_rect(TEX_WALL, Rect2(152, 40, 336, 280), true)
	draw_texture_rect(TEX_FLOOR, Rect2(164, 52, 312, 256), true)
	# South-wall doorway.
	draw_rect(Rect2(296, 308, 48, 12), Color("2c211a"))
	draw_rect(Rect2(292, 306, 4, 16), Color("54402c"))
	draw_rect(Rect2(344, 306, 4, 16), Color("54402c"))
