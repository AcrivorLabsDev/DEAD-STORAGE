# M21: Launch preparation

**Codex:** GPT-6.2 Sol, High · **Depends on:** M20

## Goal
A stable, polished 1.0 with no surprises on launch day.

## Build this
1. **Release candidate builds** weekly from a `release` branch; version 1.0.0-rcN on the main menu.
2. **Save migration**: full-game saves start fresh; the Profile can import the demo's Collection
   discoveries (one-time, opt-in).
3. **Final balance** run of the simulator with all content; document final numbers.
4. **Performance**: profile every scene at Steam Deck settings and at 4K; fix spikes over 25 ms.
5. **Stability**: a 2-hour soak test (auto-play bot using simulator strategies through real scenes at
   x4 speed) with no crashes or memory growth over 10%.
6. **Credits screen final** from `CREDITS.md` (human confirms every entry) and the Godot licence text.
7. **Achievements and cloud** retest on a Steam build.
8. **Trailer capture mode** polish (M12 tools) for the launch trailer.
9. **Asset cleanup** (on its own branch `m21-asset-cleanup`):
   - Write `tools/asset_usage.gd` (runs headless). It lists every file under `assets/` and marks it
     used if any scene, resource, script, shader, `data/*.json` or `project.godot` references it (by
     path or uid), or if a used resource depends on it (`ResourceLoader.get_dependencies`). Everything
     in `assets/_licenses/` counts as used.
   - Write `docs/asset_usage.md`: unused files grouped by pack, with sizes and the total.
   - Stop and wait. The human reviews the list, removes anything to keep, and replies "approved".
   - Then `git rm` exactly the approved files, nothing else. Run the full checks, the soak test and an
     export, and report the build size before and after.
   - List any pack that no longer has a file in the game, so the human can update `CREDITS.md`.
     Never remove a credit yourself.
10. **Launch checklist** `docs/release_checklist_launch.md` for the human: store page final, price and
   launch discount, release date set, Coming Soon live at least 2 weeks before release, build review
   submitted early, press and streamer keys list, launch-day social posts, day-one patch branch ready.

## Acceptance criteria
- [ ] Two RC builds in a row with no blocker bugs.
- [ ] Soak test passes.
- [ ] Asset cleanup merged: no missing-resource errors anywhere, build size reported.
- [ ] All checklists complete (human signs off).
