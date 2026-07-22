# Game Design Document

## Core loop

```text
Wake at home → check weather/time/town board → choose a job or personal task
→ travel and complete a short activity → receive money/reputation/materials
→ upgrade or personalize home/tools → meet people / discover changes → sleep
```

The first playable version must make this loop enjoyable in 10–15 minutes.

## Start state

The player arrives with a worn home, basic clothing, a small amount of cash, a simple tool, and no local reputation. A short opening introduces one helpful local and the job board. Do not begin with a long cutscene or a dead-relative inheritance cliché; the player chose to come, and the town offers a practical chance to reset.

## Daily structure

- Day length: 12–16 real-time minutes, pausable in menus.
- Four readable periods: morning, day, evening, night.
- Sleeping ends a day; the player may sleep early.
- Weather changes daily and alters available / profitable work, ambience, and route conditions.
- A job board refreshes each morning. A small number of reliable jobs remain; 2–4 variable jobs create choice.

## Initial jobs (vertical slice)

| Job | Core interaction | Decision | Reward |
|---|---|---|---|
| Deliver supplies | Load, travel, unload | Short safe route vs. longer better-paying route | Money + town reputation |
| Chop and stack firewood | Simple timing / placement activity | Spend energy/time for larger order | Money + wood |
| Repair a dock light | Find fault, carry parts, repair | Buy part vs. source spare | Money + relationship |

Each job must be 2–5 minutes, have clear completion criteria, and reuse shared interaction systems. Do **not** build bespoke minigames for every job.

## Progression

### Three currencies

- **Money:** purchases, repairs, upgrades.
- **Town reputation:** unlocks trusted jobs, vendor discounts, and story moments.
- **Materials:** a limited set—wood, scrap, supplies—used for home/workshop upgrades.

### Upgrade tracks

- **Home:** heat, bed, storage, kitchen, decoration, workshop corner.
- **Tools:** speed, reliability, new job capability; avoid stat clutter.
- **Mobility:** walking → basic vehicle/boat/bike appropriate to final setting; unlocks a new route or shortens a familiar one.
- **Social:** recurring people, favors, invitations, and trust—not dating mechanics in MVP.

## NPCs

Start with 5 named NPCs: caretaker/neighbor, shopkeeper, repair worker, board coordinator, and one peer. Each needs a recognizable routine, job connection, one small story arc, and a daily variation. Build 15–20 NPCs only after the vertical slice works.

## World

One compact hub: player home, town square/job board, general store, workshop, dock/yard, and two work routes. Maps are separate connected scenes, not an open world. Every area must support at least one activity, NPC schedule point, or atmospheric payoff.

## UI

- Keep HUD minimal: time, weather icon, money, one active objective.
- Board presents job cards with reward, duration estimate, location, and requirements.
- Journal records accepted jobs and relationships; it is not a giant checklist.
- Accessibility: remappable controls, scalable UI, readable pixel font, no color-only information.

## Success metric for the prototype

After one in-game week, a tester should voluntarily say some variant of: “I want one more day because I can finally afford/unlock ___.”
