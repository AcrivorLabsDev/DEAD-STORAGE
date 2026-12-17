# M15: Demo build and release candidate

**Codex:** GPT-6.2 Sol, High · **Depends on:** M14

## Goal
Ship a polished, bug-free 45 to 50 minute demo (week 1) that makes people wishlist, ready for streamers,
on itch.io and as a free Steam demo. (Steam Next Fest in June only if the post-demo decision in
docs/specs/README.md says so.)

## Player-facing result
A demo that starts fast, teaches clearly, scares well, ends on the Friday Collector and rent, and
asks for a wishlist at the moment of highest interest.

## Build this
1. **Scope lock**: `demo` preset ends after the week 1 rent screen; demo saves live in
   `user://demo/` so they never clash with the full game. Ledger is visible but locked ("in the full game") once M11 exists; v0.1 has no Ledger button.
2. **Demo end screen**: one-screen summary (cash, items delivered, Marks, seed), the strongest line from
   the Collector (human writes), **Wishlist on Steam** button (overlay), "Join the Discord" button
   (URL in `data/links.json`), Quit, Main Menu. If `data/links.json` has no Steam store URL yet (the
   Steam page may come after the itch.io release), the Wishlist button reads "Follow DEAD STORAGE"
   and opens the itch.io page instead; adding the URL later switches it back with no code change.
3. **Feedback button** (main menu and pause): opens a form URL from `data/links.json` and copies a
   report header (version, seed, day, OS, GPU) to the clipboard.
4. **First 60 seconds**: from launch to the first door opening in under 60 seconds on a new profile
   (skip intro logos after first launch, fast load).
5. **Bug bash**: fix every issue in `docs/playtest/bugs.md` tagged demo-blocker. Add regression tests
   for each logic bug fixed.
6. **Defaults review**: volume balance, sensitivity, brightness, subtitle size, PS1 intensity.
7. **Controller-only** and **Steam Deck** full playthroughs (human), fixes from them.
8. **String freeze**: generate `docs/strings_to_write.md` again; zero `[[WRITE]]` keys may remain in the
   demo build (the build script fails if any remain).
9. **Demo build size**: the demo export includes only what the demo uses. Use export filters (or
   "export selected scenes and dependencies" plus every asset path referenced in `data/`), never by
   deleting files from `assets/`. Report the build size before and after, and check the demo still
   plays start to finish with no missing-resource errors.
10. **Release checklist** `docs/release_checklist_demo.md` for the human, with both stores:
   - Steam: demo app settings, build upload, play 5+ minutes through Steam before every review
     submission, set the build live on the default branch on release day, check the base game's
     Coming Soon page is live, and send the "demo is out" notification to wishlisters.
   - itch.io: page set to free download, Windows and Linux uploads through butler, a line telling
     Windows players how to get past the SmartScreen warning (the builds aren't code-signed), a
     Steam wishlist link at the top, AI disclosure answered "no" for graphics and sound, page made
     public on release day.
   - Both: version number matches, the feedback form link works, the end-screen wishlist button opens
     the right page.
11. **System requirements**: measure the demo on the weakest PC the human has and on Steam Deck
   settings; write minimum and recommended specs to `docs/system_requirements.md` for both store
   pages. Note that only Windows and Linux are supported.

## Acceptance criteria
- [ ] Three clean full demo playthroughs in a row with no bugs blocking progress (human).
- [ ] No `[[WRITE]]` text, no debug UI, no editor-only files in the build.
- [ ] Under 60 seconds to the first door on a new profile.
- [ ] 60 fps on Steam Deck settings throughout.
- [ ] All tests pass; the build script produces the demo zip.

## Tests
- Build script fails on leftover `[[WRITE]]` keys.
- Demo save path isolation.

## Human playtest
Play the demo three times like a streamer would, talking out loud and recording. Watch the recordings:
is there any 60-second stretch with nothing interesting? Cut or speed it up.

## Out of scope
Full-game content.
