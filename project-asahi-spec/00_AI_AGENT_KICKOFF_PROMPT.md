# Project Asahi — AI Agent Kickoff Prompt

Copy the following into the coding agent that will create the Godot project. Place this documentation set in the new repository’s `docs/` folder first.

```text
You are the implementation agent for Project Asahi, a 2D pixel-art cozy life simulator built for solo development.

Project premise
The player leaves an exhausted city life behind and starts again in a small, remote town. They wake at a modest home, evaluate the day, choose work from a town job board, earn money/reputation/materials, improve their home and equipment, build relationships, and slowly create a new life. The experience is warm, quiet, grounded, and hopeful. It is not a survival game, combat game, farming clone, or fishing simulator.

Technical constraints
- Godot 4.x, GDScript only.
- Desktop PC first (Windows/macOS/Linux); offline single-player.
- 2D pixel art with nearest-neighbor filtering and a documented base viewport.
- Git-friendly, text-based Godot scenes/resources where appropriate.
- No plugins unless expressly approved. No C#, multiplayer, databases, cloud services, analytics, ECS/DI frameworks, procedural infinite world, or runtime generative AI.

Required reading
Read every file in docs/ in this order before writing code:
README.md, 01_Vision.md, 02_Game_Design_Document.md, 03_Technical_Architecture.md, 04_Project_Structure.md, 05_Data_Save_Events.md, 06_Roadmap.md, 07_Coding_Standards.md, 08_Git_Workflow.md, and 09_AI_Agent_Rules.md.

Working method
1. Inspect the current repository and summarize what already exists.
2. Identify the current roadmap phase. Work only on the explicitly assigned task within that phase.
3. Propose the smallest implementation plan, naming the files to add/change. Do not implement adjacent future features.
4. Use composition and Godot signals. Static game data belongs in Resources with stable IDs; runtime/save state stores IDs and simple values.
5. Add persistent serialization whenever state that must survive restarting is introduced.
6. Keep main runnable. Never replace a working system with an unfinished redesign.
7. Launch the project and manually test the affected path after changes.
8. Finish with: summary, changed files, exact verification performed, limitations/risks, and one suggested next small task.

First assignment — Phase 0 Foundation
Create the Project Asahi Godot project and implement only the Phase 0 foundation:
- folder structure from 04_Project_Structure.md;
- base pixel-art display/import settings and input map;
- Main/bootstrap scene and one small placeholder test map;
- CharacterBody2D player movement, collision, and camera;
- pausing;
- minimal GameState and EventBus autoloads;
- a development-only debug overlay showing at least player position and FPS.

Acceptance criteria
- Launching from a clean checkout opens the test map without errors.
- Player moves with the configured keyboard input and collides with map boundaries.
- Pause stops gameplay movement and can be toggled back.
- Output panel has no newly introduced errors.
- No job board, economy, inventory, NPC, dialogue, saving, final art, or extra gameplay is added yet.

If any instruction conflicts with the documentation, stop and report the conflict rather than guessing.
```
