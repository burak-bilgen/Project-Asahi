class_name IntroPanel
extends Panel

## One quiet card of onboarding before a new game starts.
signal closed

func _ready() -> void:
	add_theme_stylebox_override("panel", UiTheme.panel_style())
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in [&"margin_left", &"margin_right"]:
		margin.add_theme_constant_override(side, 18)
	for side in [&"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 14)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)

	var title := _make_label("DAY ONE", 17, true)
	root.add_child(title)

	var story := _make_label("You left the city this morning with a bag, a little cash, and a cabin by the northern water.
The board by the road posts honest work. One good day at a time.", 12)
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(story)

	var controls := _make_label("WASD / Arrows — move      E — interact      Esc — pause", 11)
	root.add_child(controls)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(spacer)

	var begin_button := Button.new()
	begin_button.text = "BEGIN"
	begin_button.custom_minimum_size = Vector2(140, 32)
	begin_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiTheme.apply_button_style(begin_button)
	begin_button.pressed.connect(func() -> void: closed.emit())
	root.add_child(begin_button)

func _make_label(text: String, font_size: int, bold_ish: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", UiTheme.INK)
	label.add_theme_font_size_override("font_size", font_size + (1 if bold_ish else 0))
	return label
