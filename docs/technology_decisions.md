# Technology Decisions

## TD-001: Keep Godot as the only runtime engine

**Decision:** Project Asahi remains a Godot 4.x desktop game written in GDScript. It will not embed or migrate to `d-liya/capybara_2d_engine`.

**Why:** Capybara 2.5D Engine is a separate MIT-licensed TypeScript browser engine, built around an HTML canvas, npm tooling, and its own runtime API. It is not a Godot plugin or a GDScript library. Adding it would create two rendering, input, scene, save, and export stacks without solving a current Project Asahi need.

**What we borrow instead:** its preference for a small public surface, explicit map data, reusable widgets, and focused systems.

**What we keep:** Godot scenes for presentation, Godot resources for static data, GDScript services for runtime state, and native desktop export.
