extends Interactable

## Bed: ends the day right away — the prompt itself is the consent.
func interact() -> void:
	var time_system: Variant = get_node_or_null("/root/TimeSystem")
	if time_system != null:
		time_system.sleep_to_next_day()
