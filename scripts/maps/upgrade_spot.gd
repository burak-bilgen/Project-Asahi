extends Interactable

## The empty corner only offers the shop; what gets built shows up separately.
func interact() -> void:
	var event_bus: Variant = get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.upgrade_shop_opened.emit()
