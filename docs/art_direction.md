# Project Asahi Art Direction

## Art bible boards

Two reference boards are the source of truth for look and feel:

- `docs/art/art_bible.png` — style, palette groups, seasons, tile/prop/building rosters, UI principles, NPC and vehicle examples.
- `docs/art/art_bible_winter_concept.png` — the hero mood: an Alaskan lakeside winter sunset with warm lamps and lived-in props.

Both boards are concept references only; production assets still follow the licensing rule at the bottom of this document.

Decisions adopted from the boards:

- Setting is a quiet **Alaskan town** between mountains and cold water.
- Top-down / slight isometric pixel art, 32×32 tiles, medium density, soft lighting, **no black outlines**, handcrafted feel.
- Palette works in four groups: warm accents, nature, winter, neutrals.
- Buildings to grow toward: player cabin, general store, café, garage, town hall, harbor shed.
- Props that signal "lived-in": bench, lamppost, fence, notice board, trash bin, rocks, bushes.
- Day-period lighting (morning / afternoon / sunset / night) and weather (sunny / rainy / snowing / foggy) are core atmosphere, not polish.
- UI is minimal and contextual: day name + 12-hour time + money in one cluster, one current-job card, `[E] Verb` prompts.

## Visual north star

Project Asahi is a **handcrafted coastal-town work-life game**, not a farming fantasy. Its world should feel lived-in, weathered, and quietly hopeful: wet timber, harbor lights, cold water, practical buildings, warm windows, and the evidence of ordinary work.

The visual language is a 2D pixel-art diorama with a slightly elevated camera. It uses dense environmental storytelling and a restrained, cinematic palette rather than bright farm plots, high-saturation sprites, or cartoon clutter.

## Identity rules

- No crop fields, farm animals, fantasy ruins, or rustic cottagecore as primary scenery.
- Favor docks, delivery crates, notice boards, repair sheds, small stores, bus stops, rain gear, utility poles, and compact homes.
- Make work visible: objects have a practical purpose and locations show signs of use.
- Pair cool exterior colors with limited amber light. Warmth should feel earned and localized.
- UI is paper, enamel, painted wood, and practical signage—not ornate fantasy menus.

## Base palette

| Role | Direction |
|---|---|
| Exterior | Blue-gray, slate, wet asphalt, muted pine |
| Warm accents | Faded amber, warm cream, worn cedar |
| Nature | Deep spruce, moss, cold water |
| UI | Aged paper, charcoal ink, dark bronze borders |
| Alerts | Muted rust or ochre; never neon red |

## First asset brief

The first production-ready art batch should target one **late-autumn or light-snow coastal town** and include:

1. A 32×32 seamless ground set: wet asphalt, pavement, grass, dirt, shallow snow or fallen leaves.
2. A small town façade kit: general store, job-board shelter, modest blue home, repair shed; each with warm-window variants.
3. Props: lamp post, utility pole, bench, delivery crate, notice board, bins, bicycle, dock bollard, road markings.
4. One player sprite sheet: 32×48, four-direction idle and eight-frame walk, practical outdoor clothing.
5. A UI set: paper panel, dark border, button, job-card icon, clock/weather icons.

All source images must arrive with ownership or a usable commercial license recorded alongside the asset. Generated images may be used only as mood/concept references until their licensing and production suitability are confirmed.

## Presentation plan

1. **Foundation pass:** Replace flat debug geometry with a readable town composition; add a permanent compact HUD and contextual interaction prompt.
2. **Board pass:** Make the job board a physical focal point and present jobs on an original paper-and-ink side panel.
3. **Home pass:** Show a strong before/after home state using lighting, clutter, and functional upgrades.
4. **Atmosphere pass:** Add rain/snow, water, lamps, and ambient audio only after the core loop works.
