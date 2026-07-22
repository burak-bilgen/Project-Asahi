# Technical Architecture

## Principles

- Prefer composition, signals, and small focused nodes over deep inheritance trees.
- Keep game rules independent of scene/UI nodes where practical.
- Data definitions are immutable Resources; runtime state lives in systems/save data.
- Use typed GDScript for public variables, parameters, returns, and collections where useful.
- Autoload only true global services; do not turn every manager into a singleton.

## Autoload services

| Name | Responsibility |
|---|---|
| `GameState` | Current day, time, money, reputation, unlock flags; authoritative runtime state |
| `SaveService` | Slot paths, serialization, migration, atomic writes |
| `EventBus` | Cross-system domain signals only |
| `SceneRouter` | Fade, scene transitions, spawn points |
| `AudioService` | Music/SFX routing and persisted volume settings |

## Scene composition

Each playable map is a `.tscn` with this minimum structure:

```text
MapRoot (Node2D)
├── TileLayers (Node2D / TileMapLayer children)
├── Props (Node2D)
├── Interactables (Node2D)
├── NPCs (Node2D)
├── SpawnPoints (Node2D)
├── NavigationRegion2D
└── MapController (script)
```

Player, NPC, interactable, and UI should be reusable packed scenes. A scene owns presentation and local wiring; global rules belong in systems.

## Player

- `CharacterBody2D` root.
- Child components: `InteractionComponent`, `InventoryComponent`, `Animator`, `CollisionShape2D`.
- Player state should initially be simple: `idle`, `move`, `interact`, `locked`.
- Interaction uses a small Area2D / ray-like facing probe and an `Interactable` interface convention: `can_interact(actor)`, `interact(actor)`, `get_prompt()`.

## NPC system

`NPC.tscn` uses `CharacterBody2D`, `NavigationAgent2D`, `NPCData` Resource, schedule controller, dialogue component, and interaction component. Schedules use named time blocks and locations. NPCs may fall back to idle if a target/map is unavailable—never block the game.

## Job system

`JobDefinition` is Resource data; `JobInstance` is lightweight runtime/save state. Jobs use a small objective vocabulary (`go_to`, `interact`, `collect`, `deliver`, `repair`) composed in sequences. Do not encode job behavior in dozens of unique scripts unless a job proves it needs a special mechanic.

## Recommended plugins

Use only after a concrete need and record version/license in `docs/THIRD_PARTY.md`.

- **Dialogic 2**: dialogue authoring, only when branching dialogue begins.
- **Phantom Camera**: optional camera convenience; native `Camera2D` is sufficient for MVP.
- **Aseprite importer**: optional, only if using Aseprite animation workflows.

Avoid inventory, quest, or “complete RPG” plugins initially; core systems are small enough to own and understand.
