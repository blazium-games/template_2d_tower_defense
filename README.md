# Tower Defense

![Tower Defense](https://raw.githubusercontent.com/blazium-games/template_2d_tower_defense/master/docs/media/header.png)

![Tower Defense screenshot](https://raw.githubusercontent.com/blazium-games/template_2d_tower_defense/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_2d_tower_defense/blob/master/docs/media/preview.mp4)

One lane, one defender, one spend. Primary places. Leap marches. A place you cannot afford is rejected.

Follow-on scene: `scenes/bend.tscn`.

## What you get

A small, working rule loop you can grow into a tower defense game. The opener shows one dirt lane through a meadow, one defender pad on the left, and the lane end (a stone tower) on the right. The art is CC0 pixel art from Ninja Adventure, the HUD uses the m5x7 pixel font, and every rule has a sound and an on-screen note. You start with a purse of 10 and a defender costs 4. Place a defender, march the wave, and if the lane holds you move on to the follow-on scene. The rules live in one plain script that the tests check without a window.

## How to play

- F or left click places a defender (a samurai) on the pad: the pad turns green and the purse drops by 4. Press it again on a placed pad to sell it for half the cost (the pad turns grey, +2 to the purse).
- If the purse is below 4, the place is rejected: the pad turns red, shakes, and an error tone plays.
- Space marches the wave (two slimes and a skull walk in from the left). With a defender on the pad, the defender cuts each one down, the lane holds, and the game loads `scenes/bend.tscn`. With no defender the wave walks the whole lane, the tower breaks, and the lane end turns red. A leak stays until you restart the scene.
- The HUD (top right) shows the purse, the cost, and the wave state. Escape pauses and unpauses with a "Paused" veil. Input to the lane is ignored while paused and while a wave is marching.
- The WASD stride actions are mapped and checked at boot, but nothing in this starter moves yet. They are there for your first moving piece.

## Where to start editing

- `scripts/rules.gd`: the purse, the cost, and every rule and reject. Start here.
- `scripts/presenter.gd`: turns input into rule calls, colours the pad and lane end, walks the wave, and plays the sounds and effects. The defender, purse, and wave line follow the rules every frame.
- `scenes/opener.tscn`: the lane layout, props, HUD, and camera. `scenes/bend.tscn`: the follow-on scene. `scripts/pause_veil.gd`: the pause overlay.
- `assets/`: the CC0 art, sounds, and font. See [Credits](#credits).
- `tests/gdscript/test_loop.gd`: Autowork tests for the rules. Add one for each new reject.
- `tools/capture/capture.tscn` and `tools/capture/demo_driver.gd`: the scripted demo used for the preview. Run it with `blazium --path . res://tools/capture/capture.tscn`. It plays the loop with real key and mouse events and prints a `CHECK` line for each rule. Set `DEMO_NO_CAPTIONS=1` to hide the captions and the HUD for clean stills.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

WASD or the gamepad d-pad moves (the stride actions; nothing moves in this starter yet). Space or the south gamepad button leaps. Escape or Start pauses. F, left click, or the west gamepad button is the primary action.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_lane, reset_lane, set_halt, exercise_lane`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). Docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur` (the `@blazium-games/cli` package). The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## Credits

All art, sounds, and the font are CC0 (public domain) assets from itch.io: Ninja Adventure by pixel-boy, Interface SFX Pack 1 by obsydianx, and m5x7 by managore. The full list of files is in [assets/CREDITS.md](assets/CREDITS.md).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
