# Godot 4 Project Structure

```text
ProjectAsahi/
├── project.godot
├── icon.svg
├── addons/                     # Reviewed third-party plugins only
├── assets/
│   ├── art/{characters,tiles,props,ui,effects}/
│   ├── audio/{music,sfx,ambience}/
│   └── fonts/
├── data/
│   ├── items/
│   ├── jobs/
│   ├── npcs/
│   ├── upgrades/
│   └── dialogue/
├── scenes/
│   ├── app/                    # Main, bootstrap, loading
│   ├── maps/{home,town,dock,route_one}/
│   ├── actors/{player,npc}/
│   ├── interactables/
│   ├── ui/
│   └── shared/
├── scripts/
│   ├── autoload/
│   ├── components/
│   ├── systems/{jobs,npc,time,progression}/
│   ├── resources/
│   └── utils/
├── tests/                      # Automated logic tests where viable
├── docs/
└── tools/                      # Editor-only utilities
```

## Naming

- Folders/files: `snake_case`; scenes end in `.tscn`; scripts end in `.gd`.
- Classes/resources: `PascalCase` (`JobDefinition`, `NPCData`).
- Nodes: descriptive `PascalCase` (`InteractionArea`, `SpawnPoints`).
- Signals: past tense (`job_completed`, `money_changed`).
- Never place gameplay scripts in `assets/`, and never place source art beside generated exports without clear naming.

## Import settings for pixel art

- Default texture filter: **Nearest**.
- Disable mipmaps for pixel sprites unless a tested exception exists.
- Use integer camera scaling and test at target resolutions.
- Define a base viewport early (e.g. 640×360) and document the final choice before producing final art.
