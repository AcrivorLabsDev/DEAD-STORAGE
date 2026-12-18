# DEAD STORAGE: Status

Where the build stands right now. Codex rewrites this file at the end of every task (AGENTS.md
section 10) and keeps it under 100 lines. History goes in `docs/CHANGELOG.md`.

Last updated December 18, 2026 (local)

## Now
- M04 part a is complete on `m04-auction`. The core auction resolves bids, passes, countdowns,
  settlement, and seeded rival reactions and tells. Each lot returns the remaining player cash
  and rival balances for the next lot.
- Godot 4.8 Linux checks passed with 74 tests. The simulations ran 1,000 auctions per rival
  profile and replayed each seed. Duke's first unaffordable offer averaged 62.59% of his valuation,
  and he gave the advance tell in 903 of 1,000 measured folds.
- In the editor, New Run opens Gravel Hill. F1 → Open Gravel Hill Test and F6 on
  `src/world/facility_gravel_hill.tscn` also open the lot. Walk toward the auctioneer at the active bay to start the door sequence.
  Shift sprint works in the normal lot flow.
- Six bays support seeded dressing. Three are scheduled per day and two on Friday. The
  auctioneer cuts the mounted lock, the latch rises with the door in 1.8 s, and the auctioneer
  turns back toward the player. The door trigger equips and lights the flashlight once.
  Tool switches and flashlight toggling stay available during the 15 s peek and after it ends.
  Tab opens the lot sheet with `paper_02.wav`. Step out of the bay to use F1 → Next unit.
  Storage items and furniture have fitted hitboxes along the sides and back, with a clear aisle.
- F1 has regeneration, force cursed, archetype cycling, appraisal, skip peek, and two lot
  viewpoints for free-roam. F9 hides the presentation overlays. F10 saves a dated 1920 × 1080
  nearest-neighbour PNG under `user://screenshots/`.
- The 10,080-unit facility simulation produced 34.63% cursed units and met the normal-loot
  targets. The M03 review measured a peak of 181 visible plus shadow draw calls across 50 views
  and verified the lot sheet at 1280 × 800 with the countdown and subtitles on screen.
- The three M02 editor scene saves are backed up separately on `fix/m02-scene-saves`.

## Next
- M04 part b connects the auction scene, HUD, input, day flow, barks, and debug controls. It
  also covers the live playtest and screenshot review for Milestone 1.
- Continue unlocks with run saving in M09 b for v0.2.
- Milestone 2 is the demo running through Steam (M14 a).
- Milestone 3 covers everything in v0.1 and the text freeze.
- Target: itch.io the first week of February 2027. Steam when Steamworks allows.

## Done

| Spec | Parts done | Tag | Notes |
|---|---|---|---|
| M00 | All v0.1 scope | `m00-done` | Project boot, data and RNG, developer controls, checks and exports |
| M00b | All v0.1 scope | `m00b-done` | PSX shaders, readable rule tags and playable rendering test |
| M01 | All v0.1 scope | `m01-done` | Menus, settings, rebinding, credits, and 4K UI scaling |
| M02 | All v0.1 scope | `m02-done` | Player, tool poses, device-aware prompts, carrying, and subtitles |
| M03 | Parts a and b merged | `m03-done` | Gravel Hill, seeded lots, door peek, lot sheet, screenshot mode |
| M04 | Part a on `m04-auction` |  | Auction and rival logic, validated data, seeded tests |

## Stand-ins and placeholders in the game
- Models: `PLACEHOLDER_TitleBackdrop` in `src/main.tscn` and the gray `PLACEHOLDER_ChildDrawing`
  on a box when that sign rolls.
- Data: ten cursed-item stub entries with asset references, prices and active tags until M07.
- Audio: the door uses `door_rollup_open_01.wav`, with opening playback capped at 1.8 s.
  The long `paper_03.wav` variant is removed; the lot sheet uses `paper_02.wav`.
  Wood footsteps use the existing wood creak.
- Lot-sheet text placeholders cover six previous-tenant names and the flavour line.

## Known issues
- Door slats and fence links can alias at a distance at the default internal resolution.
- Godot AI's editor test command discovers no custom suites. The project checker runs them.
- F1's collision overlay draws the player capsule around the camera during noclip. Turn off
  Show Collision Shapes to view the room exterior without the wireframe.
- The M02 playtest approved controller movement. Steam Deck, Windows, and standalone exports
  still need playtesting.

## Differences from the specs
- The flashlight equips and switches on when the cut starts. The player can change tools or toggle it during the peek.
- F9 exposes the night-clock pause state for the future Night phase. M03 has no Night scene or
  night clock to exercise it.
- New Run still requires a developer build while the auction flow ends at the peek.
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
