# Implementation Roadmap and Milestones

## Phase 0 — Foundation (1–2 weeks)

**Goal:** a clean runnable project.

- Create repository, Godot project, `.gitignore`, input map, base viewport/pixel settings.
- Add Main scene, player movement, camera, one test map, collision, pause menu.
- Add `GameState`, `EventBus`, and a development-only debug overlay.
- Deliverable: walk around a tiny map; build runs on target desktop platform.

## Phase 1 — Daily loop vertical slice (2–4 weeks)

**Goal:** one full satisfying day.

- Home → town board → accept one delivery job → complete → money → purchase one home improvement → sleep.
- Time/day, basic weather display, dialogue stub, save/load, scene transitions.
- Two maps only: home and town route.
- Deliverable: a new tester can play a 10-minute loop without developer help.

## Phase 2 — Choice and repeatability (3–5 weeks)

- Three job types using shared objective primitives.
- Board refresh/eligibility, reputation, 5 NPC schedules, two weather types.
- Home upgrade UI and 3 meaningful upgrades.
- Deliverable: 3 in-game days with distinct job choices and visible progress.

## Phase 3 — Vertical-slice polish (3–5 weeks)

- Replace placeholder art selectively; ambient audio; onboarding; error handling; balancing.
- Playtest with 5+ people, capture confusion points, fix only proven friction.
- Deliverable: 20–30 minute polished demo slice and short gameplay capture.

## Phase 4 — Production planning

Only after Phase 3 evidence: choose final setting, expand maps/jobs, define full release content, Steam page strategy, art budget. Re-estimate scope from working systems, not imagination.

## Deferred / explicitly out of scope until approved

Vehicles, boats, fishing minigames, crafting trees, romance, combat, farming, multiplayer, mod support, procedural generation, seasons beyond visual/weather proof, and 20+ NPC town simulation.

## Milestone acceptance rule

A phase is complete only when its build is playable from a clean launch, save/load works for its new state, and the core path has been manually tested. “Code exists” is not completion.
