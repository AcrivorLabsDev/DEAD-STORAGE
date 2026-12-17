# DEAD STORAGE: Status

Where the build stands right now. Codex rewrites this file at the end of every task (AGENTS.md
section 10) and keeps it under 100 lines. History goes in `docs/CHANGELOG.md`.

Last updated December 17, 2026 (local)

## Now
- Spec: M01, Main menu, pause menu and settings, demo v0.1.
- Branch: `m01-menus-and-settings`. Waiting for your playtest and merge.
- F6 on the PSX Test scene opens it directly. F1 on the title opens Debug → Open PSX Test. In the
  room, F1 still switches between the tuning panel and walking. Esc or controller Start pauses.
- New Run in the editor uses the PSX test room until the auction exists. Use it to exercise seed
  entry, copying, Streamer Mode, and the phase-change fade.
- Godot 4.8 Linux checks pass with 26 tests. Captures at 1280 × 800 and 3840 × 2160 are under
  `docs/screens/` with the `m01-` prefix. The 4K captures use a 4K render viewport.

## Next
- M02 (player, interaction, carrying, subtitles), followed by M03 a and b. M01 has no separate
  v0.2 work. Continue unlocks with run saving in M09 b for v0.2.
- Milestone 1: door peek and auction (screenshots, store page).
- Milestone 2: demo build runs through Steam (M14 a).
- Milestone 3: everything in v0.1 and text freeze.
- Target: itch.io the first week of February 2027. Steam when Steamworks allows.

## Done

| Spec | Parts done | Tag | Notes |
|---|---|---|---|
| M00 | All v0.1 scope | `m00-done` | Project boot, data and RNG, developer controls, checks and exports |
| M00b | All v0.1 scope | `m00b-done` | PSX shaders, readable rule tags and playable rendering test |

## Stand-ins and placeholders in the game
- Model: `PLACEHOLDER_TitleBackdrop` in `src/main.tscn`, pending the M03 lot.
- Audio stand-ins in use: none.
- Text keys still marked `[[WRITE: ...]]`: none.
- Debug stand-in: New Run routes to PSX Test in developer builds until the Dusk scene is playable.

## Known issues
- Godot AI's editor test command cannot load the custom suites. The project's check script runs them.
- Physical controller, Steam Deck, Windows and standalone export behavior are still unverified.
- Godot 4.8 Forward+ vertex lighting receives shadows from the first directional light. The test
  lamp still uses one directional shadow source and a separate flashlight spotlight.

## Differences from the specs
- Subtitle, prompts, hints, HUD, and future player and night settings persist and emit changes for
  the relevant gameplay systems as they land. PSX Test provides live camera FOV and look controls.
- Continue, Daily Run, Ledger and Collection show availability reasons on the title. Steam overlay
  integration belongs to M14.
- Affine warp defaults to zero for the demo. The PSX Test slider still controls it.
- GUT has no published Godot 4.8 compatibility entry, so the project uses its GDScript runner.

## Waiting on the human
- Playtest controller focus, settings persistence, volume balance, and brightness calibration.
- Steamworks onboarding (tax and identity), demo app, Steam store page and itch.io draft page.
- Capsule art and the game icon (`assets/branding/`), before milestone 1.
- ZapSplat gap sounds (DIRECTIONS.md section 2, "Audio"), before the first door-peek clip.
- Pizza Doggy's answer on Content ID, before any music ships.
- All `[[WRITE]]` text for v0.1 by milestone 3.

## Notes from the human
- (Write anything Codex should know here. Codex reads this section and never edits it.)
