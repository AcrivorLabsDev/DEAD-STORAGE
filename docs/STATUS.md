# DEAD STORAGE: Status

Where the build stands right now. Codex rewrites this file at the end of every task (AGENTS.md
section 10) and keeps it under 100 lines. History goes in `docs/CHANGELOG.md`.
Codex never changes the "Notes from the human" section.

Last updated December 16, 2026 (local)

## Now
- Spec: M00, Project setup and foundation, demo v0.1 (complete scope)
- Branch: `m00-project-setup`
- State: title and F1 debug overlay are ready for playtest. Waiting for your merge after playtest.
- Godot 4.8 Linux checks passed with 11 unit tests. Invalid data and a failing test both returned
  nonzero. Windows and Linux demo and release resource packs were smoke-tested.

## Next
- Demo v0.1 track: M00b (PS1 shaders), then M01. No M00 work is deferred to v0.2.
- Milestone 1: door peek and auction (screenshots, store page).
- Milestone 2: demo build runs through Steam (M14 a).
- Milestone 3: everything in v0.1 and text freeze.
- Target: itch.io the first week of February 2027. Steam when Steamworks allows.

## Done

| Spec | Parts done | Tag | Notes |
|---|---|---|---|
| M00 | All v0.1 scope | Pending merge | Project boot, data and RNG, developer controls, checks and export presets |

## Stand-ins and placeholders in the game
- Model: `PLACEHOLDER_TitleBackdrop` (primitive in `src/main.tscn`).
- Audio stand-ins in use: none.
- Text keys still marked `[[WRITE: ...]]`: none.
- Debug shortcuts standing in for later specs: none.

## Known issues
- PowerShell checker and native export executables are unverified on this Linux machine. The Godot
  export templates are absent.
- Godot AI's editor-only preview did not show the composed title or debug layout. Both were
  checked in the running game at 985 × 616, with the default 640 × 360 world viewport.
- The bridge's editor test tool did not discover the custom M00 suites. `tools/check.sh` runs them
  through the project's GDScript test runner.

## Differences from the specs
- No scope changes. GUT has no published Godot 4.8 compatibility entry, so M00 uses its GDScript
  runner.

## Waiting on the human
- M00 title and F1 playtest, then merge or fixes.
- Steamworks onboarding (tax and identity), demo app, Steam store page and itch.io draft page.
- Capsule art and the game icon (`assets/branding/`), before milestone 1.
- ZapSplat gap sounds (DIRECTIONS.md section 2, "Audio"), before the first door-peek clip.
- Pizza Doggy's answer on Content ID, before any music ships.
- All `[[WRITE]]` text for v0.1 by milestone 3.

## Notes from the human
- (Write anything Codex should know here. Codex reads this section and never edits it.)
