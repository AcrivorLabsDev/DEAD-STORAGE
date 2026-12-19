# DEAD STORAGE: Status

Where the build stands right now. Codex rewrites this file at the end of every task (AGENTS.md
section 10) and keeps it under 100 lines. History goes in `docs/CHANGELOG.md`.

Last updated December 19, 2026 (local)

## Now
- M05 part b is implemented on `m05-backroom`, waiting for your merge after playtesting.
- The liquidator pays exact item prices and logs each sale. Cursed items bounce back. The
  incinerator burns loaded contents for $0 after a hold, with a second hold to confirm a
  valuable burn.
- Shelf rows, the steel locker, chest freezer and drain accept items up to their zone
  capacities. Use Interact on the locker or freezer to inspect and retrieve stored items.
- The overhead switch and desk lamp update zone lighting. F1 can toggle all lights or trip
  the breaker. Hold Interact at the panel by the alley door to restore mains power.
- Punching out opens Day Summary and the next auction. Unprocessed boxes return to the
  pallet or overflow with their unit labels. Stored items and unfinished workbench contents
  also carry over within the run. The `backroom.tscn` editor save is in `87e8479`.
- The workshop was reloaded and saved in Godot with the tested aisle-facing station targets.
- Godot 4.8 Linux checks passed 90 tests. The live review measured 74 world draw calls at
  peak across 32 views with 18 boxes and 12 shelved items. Review frames are in `docs/screens/`.

## Next
- Playtest and merge M05. M06 adds scanning, followed by M08 Night. Continue unlocks with
  run saving in M09 b for v0.2.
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
| M05 | Part a merged, part b ready | | Full evening sorting loop and day handoff |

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
- Day Summary skips Night until M08. The prototype advances to the next week after Friday.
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
