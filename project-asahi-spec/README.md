# Project Asahi — Project Specification

**Project Asahi** is a solo-developer-friendly, 2D pixel-art cozy life simulator for PC. The player leaves an exhausted city life behind and starts again in a small, remote town. They choose work from a public job board, earn money, improve a modest home and equipment, become part of the town, and gradually create a life that feels like their own.

This is a living specification, written for a human developer and coding agents. Read these files in order before implementation:

1. [AI Agent Kickoff Prompt](00_AI_AGENT_KICKOFF_PROMPT.md)
2. [Vision](01_Vision.md)
3. [Game Design Document](02_Game_Design_Document.md)
4. [Technical Architecture](03_Technical_Architecture.md)
5. [Project Structure](04_Project_Structure.md)
6. [Data, Save, and Events](05_Data_Save_Events.md)
7. [Implementation Roadmap](06_Roadmap.md)
8. [Coding Standards](07_Coding_Standards.md)
9. [Git Workflow](08_Git_Workflow.md)
10. [AI Agent Rules](09_AI_Agent_Rules.md)

## Technology baseline

- Engine: **Godot 4.x**, current stable release
- Language: **GDScript**
- Target: **Windows/macOS/Linux desktop**, Steam later
- Art: **2D pixel art**, 32×32 world tiles; nearest-neighbor filtering
- Source control: **Git + GitHub**
- Initial target: a vertical slice, not a full life sim

## Non-negotiable rule

Every feature must make the player’s daily loop more interesting or make the town feel more alive. If it does neither, do not build it.

## How to use this set

Create the Godot repository as `ProjectAsahi`, copy these Markdown files into its `docs/` folder, then give the coding agent [the kickoff prompt](00_AI_AGENT_KICKOFF_PROMPT.md). The agent begins at Phase 0 and must not skip ahead.
