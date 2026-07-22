class_name PlaceholderBuilding
extends Node2D

## Temporary code-drawn facade until the slice-3 facade kit arrives.
## Origin is the bottom-center of the building, where the door meets the street.
@export var size := Vector2(120.0, 80.0)
@export var body_color := Color("8a6248")
@export var roof_color := Color("4a3a2e")
@export var door_color := Color("3a2e24")
@export var window_color := Color("e8b96a")
@export var sign_text := ""

func _draw() -> void:
	var half := size.x * 0.5
	draw_rect(Rect2(-half, -size.y, size.x, size.y), body_color)
	draw_rect(Rect2(-half - 6.0, -size.y - 8.0, size.x + 12.0, 26.0), roof_color)
	draw_rect(Rect2(-10.0, -30.0, 20.0, 30.0), door_color)
	# Warm windows against cool walls; warmth is earned and localized.
	draw_rect(Rect2(-half + 14.0, -50.0, 18.0, 16.0), window_color)
	draw_rect(Rect2(half - 32.0, -50.0, 18.0, 16.0), window_color)
	if sign_text != "":
		draw_rect(Rect2(-26.0, -size.y + 2.0, 52.0, 13.0), roof_color)
		draw_string(ThemeDB.fallback_font, Vector2(-26.0, -size.y + 12.0), sign_text, HORIZONTAL_ALIGNMENT_CENTER, 52.0, 9, Color("e8ddc0"))
