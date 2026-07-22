class_name TestMap
extends Node2D

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("31465a"))
	draw_rect(Rect2(24, 24, 592, 312), Color("6e9d6b"))
	draw_rect(Rect2(42, 42, 556, 276), Color("90b878"))
	draw_line(Vector2(70, 180), Vector2(570, 180), Color("d8c78b"), 18.0)
	draw_circle(Vector2(110, 110), 20.0, Color("4f754b"))
	draw_circle(Vector2(520, 255), 24.0, Color("4f754b"))
	draw_string(ThemeDB.fallback_font, Vector2(48, 72), "ASAHI / FOUNDATION TEST MAP", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("25352d"))
