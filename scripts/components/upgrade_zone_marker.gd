class_name UpgradeZoneMarker
extends Node2D

## Taped outline marking a free improvement zone. Once the matching upgrade is
## installed, the zone stops asking for attention.
@export var zone_rect := Rect2(0, 0, 80, 76)
@export var upgrade_id: StringName

func _ready() -> void:
	var event_bus: Variant = get_node_or_null("/root/EventBus")
	if event_bus != null:
		event_bus.upgrade_purchased.connect(func(_id: StringName) -> void: queue_redraw())

func _draw() -> void:
	var game_state: Variant = get_node_or_null("/root/GameState")
	if game_state != null and game_state.purchased_upgrades.has(upgrade_id):
		return
	draw_rect(zone_rect, Color(1, 1, 1, 0.08))
	var color := Color("e0d3a8")
	var points := [
		[zone_rect.position, Vector2(zone_rect.end.x, zone_rect.position.y)],
		[Vector2(zone_rect.end.x, zone_rect.position.y), zone_rect.end],
		[zone_rect.end, Vector2(zone_rect.position.x, zone_rect.end.y)],
		[Vector2(zone_rect.position.x, zone_rect.end.y), zone_rect.position],
	]
	for segment in points:
		_dash(segment[0], segment[1], color)

func _dash(from: Vector2, to: Vector2, color: Color) -> void:
	var length := from.distance_to(to)
	var direction := (to - from) / length
	var cursor := 0.0
	while cursor < length:
		var dash_end := minf(cursor + 6.0, length)
		draw_line(from + direction * cursor, from + direction * dash_end, color, 1.5)
		cursor += 10.0
