# AI Agent Operating Rules

## Initial instruction to give an agent

> You are implementing Project Asahi in Godot 4 using GDScript. First read every Markdown file in `docs/` (or this specification). Work only on the named phase and task. Preserve existing work. Prefer the smallest working vertical slice over generalized systems. After changes, run the project or relevant checks, report files changed, behavior verified, known limitations, and the next smallest task. Do not add unapproved features, plugins, global singletons, art pipelines, or architectural layers.

## Required behavior

1. Read existing code/docs before modifying anything.
2. State the intended implementation and files before a non-trivial change.
3. Stay within the current roadmap phase; list scope additions as proposals instead of building them.
4. Use the established folder and naming conventions.
5. Add/adjust save serialization when persistent state is introduced.
6. Use Resources for static authored data and stable IDs for saved references.
7. Keep a feature runnable at each intermediate step. Do not leave a half-converted architecture.
8. Verify by launching/checking relevant path; report evidence honestly.
9. Ask before destructive changes, dependency/plugin additions, format migrations, or replacing an established system.

## Forbidden without explicit approval

- Rewriting the project structure wholesale.
- Adding multiplayer, networking, C#, ECS frameworks, dependency injection frameworks, databases, analytics, cloud saves, or paid plugins.
- Adding content beyond the current milestone to “future-proof” code.
- Replacing placeholders with generated assets that lack usable licensing/provenance.
- Editing user-made art/audio/data unless specifically asked.

## Task prompt template

```text
Project Asahi — Current task: [one narrow outcome]
Phase: [0/1/2/3]
Read: docs/README.md through docs/09_AI_Agent_Rules.md.
Constraints: Godot 4, GDScript, no plugins unless approved, preserve existing changes.
Acceptance criteria:
- [observable result]
- [save/load behavior if relevant]
- [manual test path]
Deliver: implementation, verification summary, changed files, and one recommended next task.
Do not implement adjacent features.
```

## Scope decision test

Before any new feature, answer yes to all three: (1) Does it strengthen the daily loop? (2) Is it needed in the current phase? (3) Can it be tested in under five minutes? If not, add it to a backlog note rather than building it.
