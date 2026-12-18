# DEAD STORAGE: Status

Where the build stands right now. Codex rewrites this file at the end of every task (AGENTS.md
section 10) and keeps it under 100 lines. History goes in `docs/CHANGELOG.md`.

Last updated December 17, 2026 (local)

## Now
- M02, Player, interaction, carrying and subtitles, demo v0.1, is merged into `main`
  and tagged `m02-done`.
- Open `src/world/test_room.tscn` and press F6, or open Debug → Open Player Test (F1 on the title).
  New Run also uses Player Test in developer builds until Dusk exists. Open PSX Test remains in F1.
- Captured mouse look works. The view model uses a closed grip with the flashlight mounted
  inside the fingers. Carrying stows it and restores its prior beam state on release.
- The carry view keeps the shoulders out of frame. Wider boxes with shipping labels are heavy,
  and pickup prompts identify both weights. F1 displays live collision outlines alongside the
  existing teleport, spawn, subtitle and camera-shake shortcuts.
- The scanner is upright and the four fingers wrap over its handle. The flashlight and scanner
  show one arm, box carrying shows both, and the stethoscope uses a small equipped label
  while its prop and arms are stowed in Player Test.
- Godot 4.8 Linux checks pass with 41 tests. Native wheel input cycled all slots in both
  directions and box pickup and drop restored the appropriate poses. The 1280 × 800 follow-up
  captures use the `m02-equipped-` prefix under `docs/screens/`.

- M02 editor scene saves are on `fix/m02-scene-saves`, waiting for your merge.

## Next
- M03 a and b (storage facility and peek). M02 is fully in v0.1. Continue unlocks with run saving
  in M09 b for v0.2.
- Milestone 1: door peek and auction (screenshots, store page).
- Milestone 2: demo build runs through Steam (M14 a).
- Milestone 3: everything in v0.1 and text freeze.
- Target: itch.io the first week of February 2027. Steam when Steamworks allows.

## Done

| Spec | Parts done | Tag | Notes |
|---|---|---|---|
| M00 | All v0.1 scope | `m00-done` | Project boot, data and RNG, developer controls, checks and exports |
| M00b | All v0.1 scope | `m00b-done` | PSX shaders, readable rule tags and playable rendering test |
| M01 | All v0.1 scope | `m01-done` | Menus, settings, rebinding, credits, and 4K UI scaling |
| M02 | All v0.1 scope | `m02-done` | Player, tool poses, device-aware prompts, carrying, and subtitles |

## Stand-ins and placeholders in the game
- Model: `PLACEHOLDER_TitleBackdrop` in `src/main.tscn`, pending the M03 lot.
- Audio: wood footsteps use the existing wood creak until a dedicated set is supplied.
- Text keys still marked `[[WRITE: ...]]`: none.
- Debug stand-in: New Run opens Player Test in developer builds until Dusk is playable.

## Known issues
- Godot AI's editor test command discovers no custom suites. The project checker runs them.
- F1's collision overlay draws the player capsule around the camera during noclip. Turn off
  Show Collision Shapes to view the room exterior without the wireframe.
- The M02 playtest approved controller movement. Steam Deck, Windows, and standalone exports
  still need playtesting.

## Differences from the specs
- The player room opts into per-pixel lighting for opaque PSX surfaces so they receive spotlight
  shadows in Forward+. The shader test retains the M00b vertex-lighting path.
- Continue, Daily Run, Ledger and Collection show availability reasons on the title. Steam overlay
  integration belongs to M14.
- Affine warp defaults to zero for the demo. The PSX Test slider still controls it.
- GUT has no published Godot 4.8 compatibility entry, so the project uses its GDScript runner.

## Waiting on the human
- Steamworks onboarding (tax and identity), demo app, Steam store page and itch.io draft page.
- Capsule art and the game icon (`assets/branding/`), before milestone 1.
- ZapSplat gap sounds (DIRECTIONS.md section 2, "Audio"), before the first door-peek clip.
- Pizza Doggy's answer on Content ID, before any music ships.
- All `[[WRITE]]` text for v0.1 by milestone 3.

## Notes from the human
- (Write anything Codex should know here. Codex reads this section and never edits it.)
