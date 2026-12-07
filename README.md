# Project Asahi

A 2D pixel-art life sim, in development with Godot. You leave the city, move to a small remote town and slowly turn a poor living situation into a home.

![Art direction](docs/art/art_bible.png)

## The loop

Wake up, check the job board, take a job, get paid, improve your home, sleep.

## What is in the project

- Home and town maps, with a job board and upgrades
- Townspeople with daily schedules
- Time, weather and saving
- Separate systems for jobs, progression and time, connected through an event bus
- Headless test scripts in `tests/`

## Controls

| Key | Action |
|---|---|
| W A S D / arrows | Move |
| E | Interact |
| Enter | Accept job |
| Esc | Pause |

## Running it

Open `project.godot` in Godot 4.7 and press Play.

Design documents are in [`project-asahi-spec/`](project-asahi-spec) and [`docs/`](docs).
