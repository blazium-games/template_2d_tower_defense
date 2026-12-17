# Review: Tower Defense starter, phase 2

## What was missing or weak

- Art: the whole opener was three ColorRects on the engine's grey background (a green lane, a dark pad, a brown lane end). There was no defender, no wave, and no tower, so "march the wave" had nothing to watch: Space changed a colour or loaded the next scene instantly.
- Readability: the purse, the cost, and whether the pad was guarded were not shown anywhere. A rejected place only turned the pad red; a sell only turned it grey.
- Audio: none.
- HUD: none at all. No control hints, no pause overlay (Escape paused the tree with no visible change).
- The follow-on scene `bend.tscn` was two green rectangles on a dark polygon.
- README: relative media links (they break in the release zip), no header, no publishing or credits section.

## What changed

- Art (Ninja Adventure, CC0): a meadow (64x64 grass tile, tiled TextureRect), a dirt lane (48x48 nine-patch, tiled), trees, bushes and flowers, a stone tower at the lane end that swaps to a broken tower on a leak, a samurai defender with a shadow, and a wave of two slimes and a skull. Tiles are cut into small PNGs, so the large tileset sheets are not imported (see "Still left"). Nearest filtering and the Hub base colour as clear colour are set in `project.blazium`.
- The wave now plays out: Space sends three walkers in from the left. With a defender they stop at the pad and are cut down one by one (strike frame, cut FX, smoke, hit sound, small shake), then a success jingle and a fade before `bend.tscn` loads. Without one they walk the whole lane, the tower explodes and breaks, the lane end turns red, and the camera shakes. Input is ignored while a wave marches.
- Feedback for every rule: place (pop-in tween, confirm tone, "-4" floating text), sell (smoke, coin sound, "+2"), rejected place (red pad wobble, error tone, shake, note with purse and cost), a march on a lane that already leaked (note: restart the scene).
- HUD in m5x7 with a #231C37 panel and #AD41DE accent bar: coin icon and purse (punches when it changes), cost, wave state (pad empty / pad guarded / marching / leaked), key hints, a note line under the lane, a pause veil (`scripts/pause_veil.gd`), and "Made with Blazium". The defender, purse and wave line follow the rules every frame, so changes made through the game MCP show up too.
- `bend.tscn`: the same meadow, an L-shaped dirt lane, the tower, the defender, and a banner that says the lane held.
- `tools/capture/demo_driver.gd`: captions in m5x7 on a Hub-coloured panel, longer waits for the wave animations, and `DEMO_NO_CAPTIONS=1` to hide captions and HUD for clean stills.
- README: header, screenshot and video as absolute URLs, updated how-to-play text, "Publish on Blazium Games" and "Credits" sections. `assets/CREDITS.md` lists every copied file.
- Rules, tests and MCP tools are unchanged. The node paths the driver uses (`DefenderSlot`, `LaneEnd`, `/root/Opener`) are unchanged; `Lane` is now a NinePatchRect instead of a ColorRect.

## Still left

- The rules are still one pad and one instant march; the walkers are presentation only (no health, no path, no damage). A real wave system belongs in `rules.gd` first.
- `bend.tscn` has no script: it is a dressed follow-on scene, not a second level. The joint of its L-shaped lane is a plain dirt patch over two nine-patches, so the inner corner is square.
- No music; only seven short sounds, all quiet by default.
- Pixel art at zoom 2 with actors at scale 1.5 and 2 keeps whole screen pixels, but the window is not pixel-snapped when it is resized to a non-integer scale.
- The large Ninja Adventure tileset sheets were never imported here (only small cuts), so the known 0.6.927 importer colour scramble on big PNGs did not show up in this starter.
