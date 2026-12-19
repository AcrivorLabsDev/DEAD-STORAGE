# DEAD STORAGE: Status

Where the build stands right now. Codex rewrites this file at the end of every task (AGENTS.md
section 10) and keeps it under 100 lines. History goes in `docs/CHANGELOG.md`.

Last updated December 18, 2026 (local)

## Now
- M05 part a is on `m05-backroom`, ready for playtest before part b.
- The last Gravel Hill lot fades into Evening. Won boxes carry their original bay numbers on the
  pallet. There are 12 pallet slots and three overflow stacks.
- Carry one box to the workbench and hold Interact to cut it open. Inspect each item to turn and
  zoom it and read its liquidation value. Back leaves the item on the bench. Take it to reveal the
  next one, and Drop to set the held item down.
- The Evening HUD shows phase, week, day and cash. F1 → Open Backroom Test enters the workshop
  from the title. Its F1 menu spawns a box for the selected archetype, adds $1,000, and prints the
  zone contents to the Godot Output panel.
- `ZoneMap` tracks occupied slots and derives lighting from per-source coverage and mains power.
  The workbench, pallet, carried objects and floor drops feed the map in part a.
- The two M04 editor scene saves are included in their own commit on the M05 branch.
- Godot 4.8 Linux checks passed 86 tests. The highest world draw-call count was 117 across
  24 views with 12 pallet boxes and six overflow boxes. The delivery, workbench prompt and
  inspect review frames are under the local `docs/screens/` folder at 1280 × 800.

## Next
- Playtest M05 part a. Check hauling distance, the cut hold, inspect controls and audio.
- M05 b connects the chute, incinerator, storage, lights and breaker, and punch clock. It adds
  processing and carry-over into the next auction.
- M06 adds scanning. Continue unlocks with run saving in M09 b for v0.2.
- Milestone 2 is the demo running through Steam (M14 a). Milestone 3 covers v0.1 and the text freeze.
- Target: itch.io the first week of February 2027. Steam when Steamworks allows.

## Done

| Spec | Parts done | Tag | Notes |
|---|---|---|---|
| M00 | All v0.1 scope | `m00-done` | Project boot, data and RNG, developer controls, checks and exports |
| M00b | All v0.1 scope | `m00b-done` | PSX shaders, readable rule tags and playable rendering test |
| M01 | All v0.1 scope | `m01-done` | Menus, settings, rebinding, credits, and 4K UI scaling |
| M02 | All v0.1 scope | `m02-done` | Player, tool poses, device-aware prompts, carrying, and subtitles |
| M03 | Parts a and b merged | `m03-done` | Gravel Hill, seeded lots, peek, lot sheet, screenshot mode |
| M04 | Parts a and b merged | `m04-done` | Seeded rivals, live bids, day flow, Evening handoff |
| M05 | Part a implemented | | Backroom, delivery, workbench, inspect, HUD, ZoneMap, and debug |

## Stand-ins and placeholders in the game
- Backroom grey boxes: `PLACEHOLDER_LiquidatorChute`, `PLACEHOLDER_Incinerator`,
  `PLACEHOLDER_ChestFreezer`, `PLACEHOLDER_PunchClock`, `PLACEHOLDER_CollectorHatch`, and
  `PLACEHOLDER_BoxCutter`. The catalog phone is a visual stub.
- Existing scene placeholders: `PLACEHOLDER_TitleBackdrop`, `PLACEHOLDER_ChildDrawing`, and
  Hollis's `PLACEHOLDER_Cooler`.
- The auctioneer's chant and the rival barks use subtitles. Ten cursed-item stub entries carry
  asset references, prices and active tags until M07.
- Door cues use the supplied opening and closing recordings capped to the 1.8 s movement.
  The lot sheet uses `paper_02.wav`. Wood footsteps use the existing wood creak.

## Known issues
- Door slats and fence links can alias at a distance at the default internal resolution.
- Godot AI's editor test command discovers no custom suites. The project checker runs them.
- F1's collision overlay draws the player capsule around the camera during noclip.
- Physical controller, Steam Deck, Windows and standalone exports need playtesting.
- The three M02 editor scene saves are backed up on `fix/m02-scene-saves`.

## Differences from the specs
- Large models in the current loot catalog are scaled to fit the workbench and the carry collision.
- The cast uses the supplied Quaternius torso idle and steps by distance. Its tells use posed rigs.
- The flashlight equips and switches on when the cut starts. Tool changes remain available.
- F9 exposes the future Night clock pause state.
- The 35% cursed rate is measured across one-week runs. The stub pool can run out over four weeks.
  The generator accepts a first-run flag. Persistent first-run detection depends on Profile.
- The player rooms use per-pixel lighting for opaque PSX surfaces. The shader test retains the
  vertex-lighting path. Affine warp defaults to zero.
- Continue, Daily Run, Ledger and Collection show availability reasons. Steam integration is M14.
- GUT has no published Godot 4.8 compatibility entry, so the project uses its GDScript runner.

## Waiting on the human
- Steamworks onboarding (tax and identity), demo app, Steam store page and itch.io draft page.
- Capsule art and the game icon (`assets/branding/`) for Milestone 1.
- ZapSplat gap sounds (DIRECTIONS.md section 2, "Audio"), before the first door-peek clip.
- Pizza Doggy's answer on Content ID, before any music ships.
- Final v0.1 text review by Milestone 3.

## Notes from the human
- (Write anything Codex should know here. Codex reads this section and never edits it.)
