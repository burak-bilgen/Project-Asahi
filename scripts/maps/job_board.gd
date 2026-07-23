extends Interactable

## The board only announces itself; Main decides which panel answers.
func interact() -> void:
	var event_bus: Variant = get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.job_board_opened.emit()
