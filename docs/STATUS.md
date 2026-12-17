# DEAD STORAGE: Status

Where the build stands right now. Codex rewrites this file at the end of every task (AGENTS.md
section 10) and keeps it under 100 lines. History goes in `docs/CHANGELOG.md`.
Codex never changes the "Notes from the human" section.

Last updated December 17, 2026 (local)

## Now
- Spec: M00b, Our own PSX shaders, demo v0.1.
- Branch: `m00b-psx-shaders`.
- State: waiting for your retest and merge. The demo preset now uses zero affine warp
  after the first playtest. F1 on the title opens the PSX test shortcut.
- Godot 4.8 Linux checks passed with 19 unit tests. Retest captures at 0%, 50% and 100%
  are under `docs/screens/` with the `m00b-affine-off` prefix.
- The 1280 × 800 test held 60 FPS after warm-up on a GTX 1660 Ti. Standard materials used
  16 visible draw calls and PSX materials used 17.

## Next
- Demo v0.1 track: M01 (menus and settings) after M00b merges. M01 adds the Accessibility slider.
- M00 and M00b have no deferred v0.2 work.
- Milestone 1: door peek and auction (screenshots, store page).
- Milestone 2: demo build runs through Steam (M14 a).
- Milestone 3: everything in v0.1 and text freeze.
- Target: itch.io the first week of February 2027. Steam when Steamworks allows.

## Done

| Spec | Parts done | Tag | Notes |
|---|---|---|---|
| M00 | All v0.1 scope | `m00-done` | Project boot, data and RNG, developer controls, checks and export presets |

## Stand-ins and placeholders in the game
- Model: `PLACEHOLDER_TitleBackdrop` (primitive in `src/main.tscn`).
- Audio stand-ins in use: none.
- Text keys still marked `[[WRITE: ...]]`: none.
- Debug shortcuts standing in for later specs: none.

## Known issues
- Godot 4.8 Forward+ vertex lighting receives shadows from the first directional light. The test
  lamp uses one directional shadow source. The spotlight supplies flashlight illumination.
- Godot AI's editor test command cannot load the custom suites. The project's check script runs them.
- Windows, Steam Deck and native desktop export executables are still unverified.

## Differences from the specs
- Affine warp defaults to zero for demo v0.1. The debug slider still controls it during a test.
- The test lamp has a directional shadow source in addition to its omni light for Godot 4.8
  Forward+ vertex lighting. The test scene uses one shadow map.
- GUT has no published Godot 4.8 compatibility entry, so the project uses its GDScript runner.

## Waiting on the human
- Retest at 100% with affine warp at its new default of zero. Repeat the mouse turns
  while looking at the walls and floor, then reply with fixes or merge.
- Steamworks onboarding (tax and identity), demo app, Steam store page and itch.io draft page.
- Capsule art and the game icon (`assets/branding/`), before milestone 1.
- ZapSplat gap sounds (DIRECTIONS.md section 2, "Audio"), before the first door-peek clip.
- Pizza Doggy's answer on Content ID, before any music ships.
- All `[[WRITE]]` text for v0.1 by milestone 3.

## Notes from the human
- (Write anything Codex should know here. Codex reads this section and never edits it.)
