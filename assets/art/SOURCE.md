# Art provenance

All placeholder art in `tiles/`, `props/`, `characters/`, `ui/`, and `effects/`
is generated procedurally by project tooling — no third-party source imagery,
no AI-generated production assets. The project owns these files outright.

- `tools/generate_foundation_textures.py` — ground tiles + light gradient
- `tools/generate_sprite_textures.py` — buildings, town props, furniture,
  UI paper panel, player character sheet

Both are deterministic (seeded) and follow `docs/art_direction.md` plus the
art bible boards in `docs/art/`. They are traceable batches for slices 1–3
and are meant to be replaced selectively with licensed art later
(`docs/art/art_bible*.png` are concept references, not production assets).

Regenerate everything with:

```sh
tools/.venv/bin/python tools/generate_foundation_textures.py
tools/.venv/bin/python tools/generate_sprite_textures.py
```
