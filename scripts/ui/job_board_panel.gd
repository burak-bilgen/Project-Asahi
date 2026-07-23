class_name JobBoardPanel
extends Panel

## Paper-and-ink job board: available postings on the left, details and
## actions on the right. Built in code so the list stays data-driven.
signal closed

var _list: VBoxContainer
var _details: Label
var _rep_label: Label
var _active_label: Label
var _accept_button: Button
var _cancel_button: Button
var _buttons: Dictionary = {}
var _selected_id: StringName = &""

func _ready() -> void:
	add_theme_stylebox_override("panel", UiTheme.panel_style())
	_build()
	visibility_changed.connect(_refresh)
	var event_bus: Variant = get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.job_accepted.connect(func(_job_id: StringName) -> void: closed.emit())
		event_bus.job_completed.connect(func(_job_id: StringName) -> void: _refresh())
		event_bus.job_cancelled.connect(func(_job_id: StringName) -> void: _refresh())
	_refresh()

func _refresh() -> void:
	if not visible:
		return
	var job_system: Variant = get_node_or_null("/root/JobSystem")
	var game_state: Variant = get_node_or_null("/root/GameState")
	if job_system == null or game_state == null:
		_details.text = "The board is unavailable right now."
		return
	_rep_label.text = "Reputation: %d" % game_state.reputation
	for child in _list.get_children():
		child.queue_free()
	_buttons.clear()
	var jobs: Array = job_system.get_available_jobs()
	for job: JobDefinition in jobs:
		var button := _make_button("%s · $%d" % [job.title, job.reward_money])
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.toggle_mode = true
		button.pressed.connect(_on_job_selected.bind(job.id))
		_list.add_child(button)
		_buttons[job.id] = button
	if jobs.is_empty() and game_state.active_job_id == &"":
		_list.add_child(_make_label("No new postings today.", 11, false))
	var active: JobDefinition = job_system.get_active_definition()
	_active_label.text = "Active: %s" % active.title if active != null else ""
	_cancel_button.visible = active != null
	if jobs.is_empty():
		_selected_id = &""
		_details.text = ""
	elif not _buttons.has(_selected_id):
		_on_job_selected(jobs[0].id)
	else:
		_on_job_selected(_selected_id)
	_accept_button.disabled = _selected_id == &"" or active != null

func _on_job_selected(job_id: StringName) -> void:
	_selected_id = job_id
	for id: StringName in _buttons:
		_buttons[id].button_pressed = id == job_id
	var job_system: Variant = get_node_or_null("/root/JobSystem")
	var game_state: Variant = get_node_or_null("/root/GameState")
	var definition: JobDefinition = job_system.get_definition(job_id) if job_system != null else null
	if definition == null:
		_details.text = ""
		return
	_details.text = "%s\n\n%s\n\nReward: $%d · Reputation +%d\nSteps: %d" % [
		definition.title, definition.description, definition.reward_money,
		definition.reward_reputation, definition.objectives.size(),
	]
	_accept_button.disabled = game_state == null or game_state.active_job_id != &""

func _on_accept_pressed() -> void:
	var job_system: Variant = get_node_or_null("/root/JobSystem")
	if job_system != null and job_system.accept_job(_selected_id):
		closed.emit()

func _on_cancel_pressed() -> void:
	var job_system: Variant = get_node_or_null("/root/JobSystem")
	if job_system != null:
		job_system.cancel_job()
		_refresh()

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
	var title := _make_label("JOB BOARD", 16, true)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_rep_label = _make_label("", 11, false)
	header.add_child(_rep_label)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	root.add_child(body)

	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(200, 0)
	_list.add_theme_constant_override("separation", 6)
	body.add_child(_list)

	_details = _make_label("", 11, false)
	_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(_details)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	root.add_child(footer)
	_active_label = _make_label("", 11, false)
	_active_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_active_label)
	_cancel_button = _make_button("CANCEL JOB")
	_cancel_button.pressed.connect(_on_cancel_pressed)
	footer.add_child(_cancel_button)
	_accept_button = _make_button("ACCEPT JOB")
	_accept_button.pressed.connect(_on_accept_pressed)
	footer.add_child(_accept_button)
	var close_button := _make_button("CLOSE")
	close_button.pressed.connect(func() -> void: closed.emit())
	footer.add_child(close_button)

func _make_label(text: String, font_size: int, bold_ish: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", UiTheme.INK)
	label.add_theme_font_size_override("font_size", font_size + (1 if bold_ish else 0))
	return label

func _make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", 11)
	UiTheme.apply_button_style(button)
	return button
