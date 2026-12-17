# M14: Steam integration and the build pipeline

**Codex:** GPT-6.2 Sol, High · **Depends on:** M13

**Demo v0.1** (docs/specs/README.md, "February demo (v0.1) track"): part a (items 1, 2, 6 to 10) runs right after M08 a, so a demo
build can go to Steam for review as early as the human's Steamworks setup allows. Part b (items 3 to 5) waits for v0.2. Builds made
before the rest of v0.1 exists just need to start, play and quit cleanly.

## Goal
Make the game a proper Steam game (achievements, rich presence, cloud saves, overlay), make the same
game work as a download on itch.io, and make building and uploading repeatable for both.

## Player-facing result
Achievements pop, friends see "Week 1 · Night shift", saves follow you between PCs, the Steam overlay
pauses the game, and the Steam Deck starts with sensible settings.

## Build this
1. **GodotSteam** GDExtension (the 4.4+ release that works with Godot 4.8; check the release notes and
   test in the editor). Add it to `CREDITS.md` (MIT).
2. **SteamService** autoload wrapper: initialises Steam if available; every call is a safe no-op when
   Steam isn't running (editor, non-Steam builds). `steam_appid.txt` only in the project root for
   development, excluded from exports. App ids for full game and demo come from `data/steam.json`
   (human fills them in).
3. **Achievements** (demo set of 8, full set in M19): ids in `data/achievements.json`; unlock calls
   from `Events` signals (first unit won, first cursed item kept, survive a night with 3+ items, pay
   week 1 rent, deliver 3 items to the Collector, burn a cursed item unopened, win a unit for under $50,
   finish the demo without a Mark). Names and descriptions are string keys for the human.
4. **Rich presence**: phase and week ("Week 1 · Auction", "Week 1 · Night shift").
5. **Cloud saves**: document the Steam Auto-Cloud settings the human must set in Steamworks
   (paths for `user://saves/run.json`, `user://profile.json`, `user://settings.cfg`) in
   `docs/steam_setup.md`.
6. **Overlay**: pause on overlay open. Store link button (demo end screen, main menu "Wishlist") opens the
   store page in the overlay, or in the browser when Steam isn't available (always on itch.io). The
   store URL comes from `data/links.json`.
7. **Steam Deck**: detect Deck; default to 1280 x 800 fullscreen, internal 640 x 360, FPS cap 60,
   controller glyphs; mark text input fields to use the on-screen keyboard (seed entry).
8. **Builds**: `tools/build.ps1` / `tools/build.sh` export Windows and Linux for the `demo`, `demo_itch`
   and `full` presets, stamp version (`data/version.json`: semver + git short hash), zip them, and write
   a SteamPipe `app_build_*.vdf` from a template in `tools/steampipe/` (human fills depot ids). The
   exported Windows build uses the game icon from `assets/branding/` if the human has put one there
   (otherwise Godot's default, and say so).
9. **Logs**: write `user://logs/` (rotating, 5 files); a "Open log folder" button in Settings >
   Gameplay for bug reports.
10. **itch.io builds**: the `demo_itch` preset adds the feature tag `itch`. With that tag, SteamService
   never tries to start Steam, and store links open the Steam page in the browser. Leave the
   GodotSteam library out of itch builds if SteamService only reaches Steam through
   `Engine.has_singleton("Steam")`. `tools/build` can upload with itch.io's `butler` when it's
   installed: `butler push <zip> <user>/<game>:windows-demo` (and `linux-demo`), with
   `--userversion` from `data/version.json`; the itch user and game come from `data/links.json`.
   Write the butler setup steps for the human in `docs/steam_setup.md`, next to the Steam ones.

## Acceptance criteria
- [ ] The game runs identically with and without Steam running, and as the itch.io build.
- [ ] Achievements and rich presence work in a Steam build (human verifies).
- [ ] Builds for both presets come out of one command, with the version shown on the main menu.
- [ ] `steam_appid.txt` and editor-only folders are never in exported builds.

## Tests
- SteamService no-op mode.
- Achievement trigger mapping from events.
- Version stamping.

## Human playtest
Upload a build to a private Steam branch, install it through Steam, play it through Steam for at
least 5 minutes (Valve requires this before a build review), test overlay pause and the store link
(and achievements and cloud saves after part b), and the Steam Deck if you have one. Download the
itch.io build from your itch page (restricted or draft) and play it on a PC without Steam running.

## Out of scope
Leaderboards (optional in M18), Steam Workshop.
