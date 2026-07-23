class_name UpgradePanel
extends Panel

## Home-improvement shop: what could this corner become, and what does it
## cost? Installed upgrades report back instead of selling twice.
signal closed

var _rows: VBoxContainer
var _money_label: Label

func _ready() -> void:
	add_theme_stylebox_override("panel", UiTheme.panel_style())
	_build()
	visibility_changed.connect(_refresh)
	var event_bus: Variant = get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.upgrade_purchased.connect(func(_id: StringName) -> void: _refresh())
	_refresh()

func _refresh() -> void:
	if not visible:
		return
	var upgrade_system: Variant = get_node_or_null("/root/UpgradeSystem")
	var game_state: Variant = get_node_or_null("/root/GameState")
	if upgrade_system == null or game_state == null:
		return
	_money_label.text = "Money: $%d" % game_state.money
	for child in _rows.get_children():
		child.queue_free()
	for definition: UpgradeDefinition in upgrade_system.get_definitions():
		_rows.add_child(_build_row(upgrade_system, definition))

func _build_row(upgrade_system: Variant, definition: UpgradeDefinition) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var cost_text := "$%d" % definition.cost_money
	for key: Variant in definition.cost_materials:
		cost_text += " · %s ×%d" % [String(key).capitalize(), int(definition.cost_materials[key])]
	var text := _make_label("%s · %s\n%s" % [definition.title, cost_text, definition.description], 11)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	if upgrade_system.is_purchased(definition.id):
		var installed := _make_label("INSTALLED", 11, true)
		installed.modulate = Color("4f6b4a")
		row.add_child(installed)
	else:
		var buy_button := Button.new()
		buy_button.text = "BUILD"
		buy_button.add_theme_font_size_override("font_size", 11)
		buy_button.disabled = not upgrade_system.can_purchase(definition.id)
		UiTheme.apply_button_style(buy_button)
		buy_button.pressed.connect(func() -> void: upgrade_system.purchase(definition.id))
		row.add_child(buy_button)
	return row

func _build() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in [&"margin_left", &"margin_right"]:
		margin.add_theme_constant_override(side, 14)
	for side in [&"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 10)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var title := _make_label("HOME IMPROVEMENTS", 16, true)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_money_label = _make_label("", 11, false)
	header.add_child(_money_label)

	_rows = VBoxContainer.new()
	_rows.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 8)
	root.add_child(_rows)

	var hint := _make_label("Built improvements appear in the room right away.", 10, false)
	hint.modulate = Color(0.32, 0.26, 0.18)
	root.add_child(hint)

	var footer := HBoxContainer.new()
	root.add_child(footer)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.add_theme_font_size_override("font_size", 11)
	UiTheme.apply_button_style(close_button)
	close_button.pressed.connect(func() -> void: closed.emit())
	footer.add_child(close_button)

func _make_label(text: String, font_size: int, bold_ish: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", UiTheme.INK)
	label.add_theme_font_size_override("font_size", font_size + (1 if bold_ish else 0))
	return label
