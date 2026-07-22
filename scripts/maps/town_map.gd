class_name TownMap
extends Node2D

## Slice-1 foundation pass: three readable bands — storefronts up top, the road
## as the practical spine, and the shoreline below. Ground surfaces use the
## generated placeholder tiles (see assets/art/tiles/SOURCE.md); slice 3 swaps
## both tiles and code-drawn details for the licensed set.
const TEX_MOSS := preload("res://assets/art/tiles/moss.png")
const TEX_PAVEMENT := preload("res://assets/art/tiles/pavement.png")
const TEX_ASPHALT := preload("res://assets/art/tiles/asphalt.png")
const TEX_SAND := preload("res://assets/art/tiles/sand.png")
const TEX_PATH := preload("res://assets/art/tiles/path.png")
const TEX_WATER := preload("res://assets/art/tiles/water.png")
const TEX_PLANKS := preload("res://assets/art/tiles/planks.png")

func _draw() -> void:
	# Upper band: moss and a dark tree line behind the storefronts.
	draw_texture_rect(TEX_MOSS, Rect2(0, 0, 640, 360), true)
	draw_rect(Rect2(0, 0, 640, 30), Color("22331f"))
	for x in [40, 110, 180, 260, 340, 420, 500, 580]:
		draw_circle(Vector2(x, 26), 16.0, Color("2f4527"))
	# Sidewalk, then the road spine with center dashes.
	draw_texture_rect(TEX_PAVEMENT, Rect2(0, 108, 640, 24), true)
	draw_texture_rect(TEX_ASPHALT, Rect2(0, 132, 640, 64), true)
	for x in range(16, 624, 48):
		draw_rect(Rect2(x, 162, 24, 4), Color("c9bd8f"))
	# Crossing from the job-board square down to the shore.
	for y in range(136, 192, 12):
		draw_rect(Rect2(338, y, 32, 6), Color("c9c4b2"))
	# Lower band: promenade, sand, and the packed path to the pier.
	draw_texture_rect(TEX_PAVEMENT, Rect2(0, 196, 640, 18), true, Color(0.9, 0.88, 0.84))
	draw_texture_rect(TEX_SAND, Rect2(0, 214, 640, 90), true)
	draw_texture_rect(TEX_PATH, Rect2(338, 214, 32, 92), true)
	# Cold water; the walkable bounds stop at the waterline.
	draw_texture_rect(TEX_WATER, Rect2(0, 304, 640, 56), true)
	draw_rect(Rect2(0, 330, 640, 30), Color(1, 1, 1, 0.15))
	draw_rect(Rect2(0, 304, 640, 2), Color("7fa3ad"))
	# Pier deck reaching over the waterline.
	draw_texture_rect(TEX_PLANKS, Rect2(314, 288, 80, 20), true)
	draw_circle(Vector2(320, 302), 3.0, Color("4a3828"))
	draw_circle(Vector2(388, 302), 3.0, Color("4a3828"))
