extends Label

## Single contextual objective; framed as a job card while a job is active.
func _ready() -> void:
	add_theme_stylebox_override("normal", UiTheme.panel_style())

func _process(_delta: float) -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	if game_state == null:
		text = ""
		return
	if game_state.active_job_id != &"":
		text = "CURRENT JOB\n%s" % game_state.get_objective_text()
	else:
		text = game_state.get_objective_text()
