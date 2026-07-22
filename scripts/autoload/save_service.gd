extends Node

const SAVE_VERSION := 1
const SLOT_PATH := "user://saves/slot_01.json"

func has_save() -> bool:
	return FileAccess.file_exists(SLOT_PATH)

func save_game_state(game_state: Node) -> bool:
	if not game_state.has_method("to_save_data"):
		push_error("Save failed: GameState has no serializable data.")
		return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://saves"))
	var payload := {
		"save_version": SAVE_VERSION,
		"world": game_state.to_save_data(),
	}
	var temporary_path := SLOT_PATH + ".tmp"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		push_error("Save failed: could not open temporary save file.")
		return false
	file.store_string(JSON.stringify(payload))
	file.close()

	var absolute_save := ProjectSettings.globalize_path(SLOT_PATH)
	var absolute_backup := absolute_save + ".bak"
	var absolute_temporary := ProjectSettings.globalize_path(temporary_path)
	if FileAccess.file_exists(SLOT_PATH):
		DirAccess.rename_absolute(absolute_save, absolute_backup)
	return DirAccess.rename_absolute(absolute_temporary, absolute_save) == OK

func load_game_state(game_state: Node) -> bool:
	if not FileAccess.file_exists(SLOT_PATH) or not game_state.has_method("apply_save_data"):
		return false
	var file := FileAccess.open(SLOT_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or int(parsed.get("save_version", -1)) != SAVE_VERSION:
		return false
	var world: Variant = parsed.get("world", {})
	if not world is Dictionary:
		return false
	game_state.apply_save_data(world)
	return true
