extends Node

const MAP_SCENES := {
	&"home": preload("res://scenes/maps/home/home_map.tscn"),
	&"town": preload("res://scenes/maps/town/town_map.tscn"),
}

var _host: Node2D
var _fader: ColorRect

func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 4
	add_child(layer)
	_fader = ColorRect.new()
	_fader.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fader.color = Color(0, 0, 0, 0)
	_fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fader)

func register_host(host: Node2D) -> void:
	_host = host

func fade_out_in(action: Callable) -> void:
	if _fader == null:
		action.call()
		return
	var tween := create_tween()
	tween.tween_property(_fader, "color:a", 1.0, 0.25)
	tween.tween_callback(action)
	tween.tween_property(_fader, "color:a", 0.0, 0.35)

func change_map(map_id: StringName, spawn_id: StringName) -> bool:
	if _host == null or not MAP_SCENES.has(map_id):
		return false
	var map_scene: PackedScene = MAP_SCENES[map_id]
	for child in _host.get_node("MapContainer").get_children():
		child.queue_free()
	var map := map_scene.instantiate()
	_host.get_node("MapContainer").add_child(map)
	var spawn := map.get_node_or_null("SpawnPoints/%s" % spawn_id) as Marker2D
	if spawn == null:
		push_error("Map spawn is unavailable: %s/%s" % [map_id, spawn_id])
		return false
	var player := _host.get_node("Player") as PlayerController
	player.global_position = spawn.global_position
	# The active map owns the walkable area; the player only clamps to it.
	var bounds := map.get_node_or_null("MapBounds") as MapBounds
	if bounds != null and player != null:
		player.walkable_bounds = bounds.walkable_rect
	var game_state: Variant = get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.map_id = map_id
		game_state.spawn_id = spawn_id
	return true
