extends Interactable

## Talk is only offered while the NPC is actually present in this map.
func can_interact() -> bool:
	var npc := get_parent() as NPC
	return npc != null and npc.visible

func interact() -> void:
	var npc := get_parent() as NPC
	if npc != null:
		npc.show_line()
