# Phase 1 Execution Plan

## Current goal

Deliver one complete, testable day: home → job board → one delivery → payment → one home improvement → sleep.

## Ordered implementation slices

1. World foundation: map layout, route landmarks, walkable bounds, spawn points, and a reusable location composition pattern.
2. Interface foundation: title screen, pause/settings shell, HUD hierarchy, interaction prompts, and a single visual language for panels.
3. Art integration: replace code-drawn placeholders with licensed tile, prop, character, and UI assets in traceable batches.
4. Job board: one authored delivery definition and accept/cancel flow.
5. Delivery: collect a parcel at the board, reach a marked destination, and complete the handoff.
6. Reward and progress: money, one purchasable home improvement, and clear before/after feedback.
7. Day closure: sleep, weather/day rollover, save/load verification, and short onboarding copy.

## Guardrails

- Do not add another gameplay mechanic before slices 1–3 make the game readable and pleasant to inhabit.
- The delivery must be about navigating a place and helping a person, not harvesting or farming.
- Each slice stays independently playable before the next begins.
- Visual assets are introduced in small, traceable batches and never replace working gameplay with an unfinished art pass.
