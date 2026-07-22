class_name UiTheme
extends RefCounted

## Shared slice-2 visual language: aged-paper panels, dark timber borders,
## calm cream text, muted green confirmations (docs/world_foundation_plan.md).
const PAPER := Color("e8dcc0")
const TIMBER := Color("3d2f1f")
const INK := Color("292015")
const CREAM := Color("f5ecd7")
const GREEN := Color("4f6b4a")
const GREEN_HOVER := Color("5f7d58")
const GREEN_PRESS := Color("42583e")

static func panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER
	style.border_color = TIMBER
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style

static func apply_button_style(button: Button) -> void:
	var normal := _button_box(GREEN)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", _button_box(GREEN_HOVER))
	button.add_theme_stylebox_override("pressed", _button_box(GREEN_PRESS))
	button.add_theme_stylebox_override("focus", _button_box(GREEN_HOVER))
	button.add_theme_stylebox_override("disabled", _button_box(Color("7a7568")))
	button.add_theme_color_override("font_color", CREAM)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", CREAM)
	button.add_theme_color_override("font_disabled_color", Color("b8b2a2"))

static func _button_box(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = TIMBER
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	return style
