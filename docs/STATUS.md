# DEAD STORAGE: Status

Where the build stands right now. Codex rewrites this file at the end of every task (AGENTS.md
section 10) and keeps it under 100 lines. History goes in `docs/CHANGELOG.md`.

Last updated December 18, 2026 (local)

## Now
- M03 part a, Gravel Hill lot and seeded unit generation, is on `m03-facility-and-peek`.
  Open Debug → Open Gravel Hill Test (F1 on the title), or run
  `src/world/facility_gravel_hill.tscn` with F6. F1 in the lot has arrival and gate viewpoints.
- Six bays are built. The generator schedules three per day and two on Friday. All doors are closed
  in part a. New Run still opens Player Test in developer builds.
- Gravel Hill playtest fixes restore Shift sprint in the preview, F flashlight while sprinting,
  tool switching while sprinting, and the stethoscope HUD label. Added collision for the bin, gate bollards and lamp post, and
  aligned the office collider with its front wall.
- The flashlight lights the gravel, the office retains its colors from the fence, and the office
  sign uses unsnapped geometry. Removed the two road tiles in front of the office.
- Linux Godot 4.8 checks passed with 55 tests. The 10,080-unit demo simulation produced 34.63%
  cursed units and met all normal-loot targets.
  Visible plus shadow draw calls peaked at 233 across 18 sampled views.
- The three M02 editor scene saves are backed up separately on `fix/m02-scene-saves`.

## Next
- Playtest M03 a, then implement M03 b on the same branch. Part b covers dressing, door and peek,
  lot sheets, generator debug controls and screenshot mode.
- Continue unlocks with run saving in M09 b for v0.2.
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
| M03 | Part a | Pending part b | Dusk lot, seeded units, generator data and tests |

## Stand-ins and placeholders in the game
- Model: `PLACEHOLDER_TitleBackdrop` in `src/main.tscn`.
- Data: ten cursed-item stub entries with asset references, prices and active tags until M07.
- Audio: wood footsteps use the existing wood creak until a dedicated set is supplied.
- Text keys still marked `[[WRITE: ...]]`: six previous-tenant names for M03 b.
- Debug stand-in: New Run opens Player Test in developer builds until Dusk is playable.

## Known issues
- Door slats and fence links can alias at a distance at the default internal resolution.
- Godot AI's editor test command discovers no custom suites. The project checker runs them.
- F1's collision overlay draws the player capsule around the camera during noclip. Turn off
  Show Collision Shapes to view the room exterior without the wireframe.
- The M02 playtest approved controller movement. Steam Deck, Windows, and standalone exports
  still need playtesting.

## Differences from the specs
- The 35% acceptance rate is measured across one-week demo runs. The ten-item placeholder pool
  can run out across four weeks. Generation still excludes all previously assigned cursed IDs.
- The generator accepts a first-run flag for The Little Dancer. Persistent first-run detection
  depends on the future profile implementation.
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
