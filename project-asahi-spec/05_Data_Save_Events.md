# Resource, Save, and Event Architecture

## Static data: Godot Resources

Use `.tres` Resources for authored, version-controlled definitions:

```gdscript
class_name JobDefinition
extends Resource

@export var id: StringName
@export var title: String
@export_multiline var description: String
@export var reward_money: int
@export var reputation_reward: int
@export var required_flags: Array[StringName]
@export var objectives: Array[JobObjectiveDefinition]
```

Likewise define `ItemData`, `NPCData`, `UpgradeDefinition`, and `WeatherDefinition`. IDs are stable, lowercase `snake_case`; never use display text as identity.

## Runtime state

Runtime state stores IDs and values—not duplicated Resources or Nodes. Examples: accepted job ID/objective index, player inventory `{item_id: count}`, NPC affinity, home upgrade levels, current map/spawn point.

## Save system

- One JSON save per slot at `user://saves/slot_01.json`; settings separate at `user://settings.json`.
- Include `save_version`, ISO timestamp, playtime seconds, and a small preview section (day, money, location).
- Write to `*.tmp`, then rename/replace only after success. Keep the previous save as `.bak`.
- Validate types and missing IDs while loading. Unknown optional data must degrade gracefully.
- Add migration functions keyed by save version before public builds. Never silently discard a slot.

Minimal shape:

```json
{"save_version":1,"world":{"day":3,"time_minutes":480,"weather_id":"clear"},"player":{"map_id":"town","spawn_id":"board","money":180,"inventory":{"wood":4}},"progression":{"home_level":1,"flags":["met_mara"]}}
```

## Event bus

Use direct signals for parent-child/local communication. Use `EventBus` only for domain events crossing systems:

```gdscript
signal money_changed(new_amount: int, delta: int)
signal day_started(day: int)
signal job_accepted(job_id: StringName)
signal job_completed(job_id: StringName)
signal upgrade_purchased(upgrade_id: StringName)
```

Rules: events announce facts, not commands; listeners must tolerate being absent; no UI business rules inside EventBus; connect/disconnect safely for scene-local listeners.
