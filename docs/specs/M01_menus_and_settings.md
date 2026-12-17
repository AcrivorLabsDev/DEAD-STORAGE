# M01: Main menu, pause menu and settings

**Codex:** GPT-6.2 Sol, Medium · **Depends on:** M00

## Goal
Build every menu the player needs from day one: main menu, pause, full settings with live apply and
saving, control rebinding, and credits. Doing this early means every later playtest uses real
settings (volume, sensitivity, brightness).

## Player-facing result
A main menu that works with mouse, keyboard and controller. Esc/Start pauses anywhere. Every setting
applies immediately and is remembered next launch.

## Build this

### Main menu (`src/ui/main_menu.tscn`)
Buttons: **Continue** (disabled with no save), **New Run** (optional seed entry field, blank = random),
**Daily Run** (disabled until M18), **Ledger** (disabled until M11), **Collection** (disabled until M11),
**Settings**, **Credits**, **Quit**. Background: a dusk shot of the storage lot (placeholder colour
until M03 exists), slow camera drift, ambience.

### Pause menu (`src/ui/pause_menu.tscn`)
- Opens on `pause` from any gameplay scene. Pauses the game tree (`get_tree().paused`) except UI, audio
  for UI, and subtitles. The night clock and all timers stop.
- Buttons: **Resume**, **Settings**, **Controls** (reference card of current bindings), **Seed**
  (shows the code, click to copy; hidden in Streamer Mode), **Return to Main Menu** (confirm dialog:
  "Progress since the start of this phase will be lost"), **Quit to Desktop** (confirm).
- Pausing is blocked during the 1-second fade of a scene change (queue it instead).
- Opening the Steam overlay or losing window focus pauses automatically (setting, default on).

### Settings (`src/ui/settings/`), five tabs

| Tab | Settings (default) |
|---|---|
| **Audio** | Master (80), Music (70), SFX (80), Ambience (80), Voice (90), UI (70). Sliders 0 to 100 mapped to dB with a perceptual curve; 0 mutes the bus |
| **Controls** | Mouse sensitivity 0.1 to 3.0 (1.0); controller look sensitivity 0.1 to 3.0 (1.0); invert Y mouse (off); invert Y controller (off); sprint toggle or hold (hold); crouch toggle or hold (toggle); interact hold-to-confirm for destructive actions (on); **rebinding** for every action, keyboard/mouse and controller columns, with conflict warning and "swap" option; Reset to defaults |
| **Video** | Window mode (fullscreen / borderless / windowed); resolution (windowed only); VSync (on); FPS cap 30/60/90/120/unlimited (unlimited); internal resolution 480x270 / 640x360 / 960x540 / native (640x360); brightness slider with a calibration image ("adjust until the left symbol is barely visible"); FOV 60 to 100 (75); head bob (on); camera shake 0 to 100% (100) |
| **Accessibility** | Subtitles (on); subtitle size S/M/L (M); subtitle background opacity 0 to 100 (60); PS1 effects intensity 0 to 100 (100, controls vertex wobble and dither); reduce flashing lights (off); high-contrast prompts (off); hold-to-interact vs press (press) |
| **Gameplay** | Show hints (on); HUD layout compact / classic (classic); Streamer Mode (off, hides seed) |

- Every change applies **immediately** (volume while dragging, sensitivity live, video on release).
- Each tab has **Reset tab to defaults**. Settings save on menu close and on quit to
  `user://settings.cfg` with a `version` key. Unknown or missing keys fall back to defaults.
- Video changes that can break the display (resolution, window mode) show a 10-second "Keep these
  settings?" confirm that reverts if not confirmed.

### Credits (`src/ui/credits.tscn`)
Scrolls the text of `CREDITS.md` section 5 (store it as `data/credits.json`, human-maintained), plus a
"Third-party licenses" button that shows the Godot licence text built from
`Engine.get_license_info()` and `Engine.get_copyright_info()`.

### Navigation
- Full controller and keyboard navigation, visible focus outline, B/Esc goes back one level.
- Readable at 1280 x 800 (Steam Deck): minimum body text 22 px, headers 32 px.
- Look: plain text menus over a dark 3D scene (no UI kit, no pixel-art frames; AGENTS.md section 7).
  Fonts: Special Elite for headers and menu items, a clean sans for settings labels (use the Godot
  default or a free OFL font already in `assets/fonts/`). Menu sounds from `assets/audio/ui/`.

## Acceptance criteria
- [ ] All main menu buttons work or are visibly disabled with a reason tooltip.
- [ ] Pause works in the test room from M00 and freezes all gameplay timers.
- [ ] Every setting in the table exists, applies live, persists across restarts, and resets per tab.
- [ ] Rebinding works for keyboard/mouse and controller, detects conflicts, and survives restart.
- [ ] Removing `settings.cfg` restores defaults without errors; a corrupted file is backed up and replaced.
- [ ] Entire menu flow is usable with a controller only.
- [ ] No text is cut off at 1280 x 800 or at 3840 x 2160.

## Tests
- Settings round trip (save, load, compare) and default fallback for missing keys.
- Volume slider to dB mapping (0 mutes, 100 = 0 dB, monotonic).
- Rebinding conflict detection and swap.
- Version upgrade of an older settings file.

## Human playtest
Change every setting, quit, relaunch, confirm they stuck. Rebind interact to Q, check the prompt shows
Q. Navigate everything with a controller. Check the brightness calibration image.

## Out of scope
In-game HUD, subtitles rendering (M02 adds the subtitle display), Steam overlay detection (M14).

## Notes
Store settings as typed values (float/int/bool/string), not strings. Keep a single source of defaults
in `src/autoload/settings_defaults.gd`.
