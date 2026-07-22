# Tile provenance

All `*.png` files in this folder are generated procedurally by
`tools/generate_foundation_textures.py` (deterministic, seeded, no third-party
source imagery). The project owns them outright; no external license applies.

They are placeholder foundation surfaces for slice 1 and are meant to be
replaced by the licensed tile set described in `docs/art_direction.md`
during slice 3. Regenerate with:

```sh
tools/.venv/bin/python tools/generate_foundation_textures.py
```
