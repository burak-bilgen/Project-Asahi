class_name SettingsPanel
extends Panel

## Shared settings content for title and pause: master volume today,
## remappable controls later (per GDD accessibility notes).
signal closed

func _ready() -> void:
	add_theme_stylebox_override("panel", UiTheme.panel_style())
	_build()

func _build() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in [&"margin_left", &"margin_right"]:
		margin.add_theme_constant_override(side, 16)
	for side in [&"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 12)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)

	root.add_child(_make_label("SETTINGS", 16, true))
	root.add_child(_make_label("MASTER VOLUME", 11, false))

	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.custom_minimum_size = Vector2(180, 20)
	var audio_service: Variant = get_node_or_null("/root/AudioService")
	if audio_service != null:
		slider.value = audio_service.volume
	slider.value_changed.connect(_on_volume_changed)
	root.add_child(slider)

	var note := _make_label("Controls can be remapped in a later update.", 10, false)
	note.modulate = Color(0.32, 0.26, 0.18)
	root.add_child(note)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(spacer)

	var back_button := Button.new()
	back_button.text = "BACK"
	back_button.custom_minimum_size = Vector2(110, 30)
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	UiTheme.apply_button_style(back_button)
	back_button.pressed.connect(func() -> void: closed.emit())
	root.add_child(back_button)

func _on_volume_changed(value: float) -> void:
	var audio_service: Variant = get_node_or_null("/root/AudioService")
	if audio_service != null:
		audio_service.set_volume(value)
		audio_service.play_sfx(&"ui_confirm")

func _make_label(text: String, font_size: int, bold_ish: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", UiTheme.INK)
	label.add_theme_font_size_override("font_size", font_size + (1 if bold_ish else 0))
	return label
