# Git Workflow

## Repository rules

- Use a private GitHub repository from day one; push at least daily.
- Commit source, scenes, Resources, project settings, authored assets, and documentation.
- Ignore `.godot/`, exported builds, local saves, `.import` artifacts if generated, and OS/editor clutter.
- Use Git LFS only for large binary audio/art when normal Git becomes measurably painful; do not add it preemptively.

## Branches and commits

- `main` is always runnable.
- Short-lived branches: `feat/job-board`, `fix/save-load`, `docs/roadmap`.
- Commit small coherent units using imperative messages:
  - `feat: add job board acceptance flow`
  - `fix: preserve active job after loading`
  - `docs: define save migration policy`
- Do not combine refactors, asset imports, and new features in one commit when avoidable.

## Before merge / push

1. Run the affected game path.
2. Inspect Godot output for errors.
3. Confirm no save files or generated build folders are staged.
4. Update relevant docs when a system contract changed.

## Releases

Tag playable milestones, e.g. `v0.1.0-vertical-slice`. Preserve a short changelog and a tested build artifact outside the repository.
