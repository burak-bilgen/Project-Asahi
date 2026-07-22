class_name HomeMap
extends Node2D

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("24313b"))
	draw_rect(Rect2(40, 38, 560, 284), Color("b18b62"))
	draw_rect(Rect2(56, 54, 528, 252), Color("d5b77c"))
	draw_rect(Rect2(78, 92, 170, 105), Color("6f8e9a"))
	draw_rect(Rect2(420, 75, 105, 150), Color("8a6046"))
	draw_rect(Rect2(275, 246, 90, 60), Color("594235"))
	draw_string(ThemeDB.fallback_font, Vector2(64, 78), "YOUR MODEST HOME", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("433528"))
