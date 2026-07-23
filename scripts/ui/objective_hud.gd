extends Label

## Single contextual objective; framed as a job card while a job is active.
var _player: Node2D

func _ready() -> void:
	add_theme_stylebox_override("normal", UiTheme.panel_style())
	var scene := get_tree().current_scene
	if scene != null:
		_player = scene.get_node_or_null("Player") as Node2D

func _process(delta: float) -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	if game_state == null:
		text = ""
		return
	var job_system: Variant = get_node_or_null("/root/JobSystem")
	var objective_text := "Visit the job board"
	if job_system != null:
		objective_text = job_system.get_objective_text()
	if game_state.active_job_id != &"":
		text = "CURRENT JOB\n%s" % objective_text
	else:
		text = objective_text
	UiTheme.fade_if_covered(self, _player, delta)
