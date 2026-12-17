# M00: Project setup and foundation

**Codex:** GPT-6.2 Sol, Medium · **Depends on:** nothing (assets already imported by the human)

## Goal
Lay the foundation every later spec builds on: folders, autoloads, input actions, the low-resolution
render pipeline, data loading, seeded randomness, the debug menu, tests and check scripts.

## Player-facing result
Running the project opens a placeholder title scene rendered through the PS1 pipeline. F1 opens the
debug menu. Nothing else is playable yet.

## Build this
1. **Folders** exactly as in `AGENTS.md` section 2. Add `.gitkeep` files to empty folders.
2. **Autoload stubs** for `Events, Settings, Audio, Data, RunState, Profile, SaveManager, SceneRouter,
   Rng, Debug` with typed, documented empty APIs. Register them in `project.godot` in that order.
3. **Input actions** (keyboard/mouse and controller defaults):
   `move_forward, move_back, move_left, move_right, look_up, look_down, look_left, look_right,
   sprint, crouch, interact, flashlight, use_tool, secondary, drop, clipboard, bid, pass_unit,
   tool_1, tool_2, tool_3, tool_4, tool_next, tool_prev, pause, debug_menu`.
   Keys per GDD section 12. Controller: left stick move, right stick look, A interact, B drop,
   X flashlight, Y clipboard, RT use tool, LT secondary, RB/LB tool next/prev, Start pause,
   bid on A while at the auction (context), D-pad up pass_unit.
4. **Render pipeline** in `src/main.tscn`:
   - `GameViewport`: SubViewportContainer (stretch on) holding a SubViewport at 640 x 360,
     nearest texture filter, the 3D world renders here.
   - `UILayer`: CanvasLayer at native resolution for all UI, so text stays sharp.
   - Internal resolution is read from `Settings` (480 x 270, 640 x 360, 960 x 540 or native).
   - The PS1 shaders and `PsxMaterializer` come in the next spec (M00b, our own shaders). For now
     leave imported materials as they are.
5. **Data loader** (`Data` autoload): loads every `data/*.json` at startup, validates each against a
   simple schema in `data/schemas/*.schema.json` (required keys, types, enum values, numeric ranges),
   and pushes a clear error naming the file and key if anything is wrong. Create starter files:
   `economy.json` (all numbers from GDD section 9), `auction.json` (GDD 5.2), `night.json`
   (35 s per hour, start 00:00, end 06:00), `strings/en.csv` (header only plus a few UI keys).
6. **Rng**: `Rng.start_run(seed: String)`, `Rng.stream(name: String) -> RandomNumberGenerator`
   seeded from hash(seed + week + day + name). `Rng.make_seed_code()` returns codes like `GRAVEL-7Q4M`
   (word list in `data/seed_words.json`, 4 base-32 characters, no ambiguous letters).
7. **Debug menu** (`src/debug/debug_menu.tscn`, F1, dev builds only): a panel of buttons that later
   specs add to. Start with: show FPS and draw calls, show current seed, reload data, toggle
   collision shapes. Hidden and stripped when the `demo` or `release` feature tag is set.
8. **Tests**:
   - Check whether a GUT release officially supports Godot 4.8. If yes, install it in `addons/gut/`.
   - If not, write a minimal runner: `tests/run_tests.gd` (extends SceneTree) that finds
     `tests/unit/test_*.gd`, runs every `test_*` method on classes extending `tests/framework/test_case.gd`
     (asserts: `assert_eq, assert_ne, assert_true, assert_false, assert_almost_eq, assert_has`),
     prints a summary and calls `quit(1)` on any failure.
   - One sample test for `Rng` determinism.
9. **Check scripts** `tools/check.sh` and `tools/check.ps1`. Read the Godot binary path from the
   `GODOT` environment variable. Steps: headless import, parse-check all scripts, validate data,
   run tests. Scan output for `SCRIPT ERROR`, `Parse Error`, `ERROR:` and fail if found. Also fail if
   any `.gd` file under `src/`, `tests/` or `tools/` contains `"""` (Python-style docstrings; AGENTS.md
   section 4).
10. **Export presets** for Windows and Linux. Exclude `addons/godot_ai/*`, `addons/gut/*`, `tests/*`,
    `docs/*`, `tools/*` from every preset. Add custom feature tags `demo` and `release`.
11. `docs/CHANGELOG.md` with the first entry. `.gitignore` for Godot 4 (also ignore `docs/screens/`,
    where your screenshots go) and `.gitattributes` for Git LFS
    (`*.glb *.gltf *.png *.jpg *.wav *.ogg *.mp3 *.ttf *.otf`).

## Acceptance criteria
- [ ] Project opens in Godot 4.8 with no errors or warnings in the output.
- [ ] F5 shows the placeholder title scene rendered at 640 x 360 and scaled up with crisp pixels; UI
      text on top is sharp.
- [ ] F1 toggles the debug menu; it shows FPS, draw calls and seed.
- [ ] Breaking a value in `economy.json` (e.g. a string where a number belongs) produces a clear error
      naming the file and key.
- [ ] `Rng.stream("x")` gives identical sequences for the same seed, week and day, and different ones
      otherwise.
- [ ] `tools/check` passes; introducing a failing test makes it fail with a non-zero exit.
- [ ] Export presets exist and exclude the editor-only folders.

## Tests
- Rng determinism and independence of streams.
- Seed code format and round trip (code to seed and back).
- Data validation: a valid sample passes, three invalid samples fail with the right messages.

## Human playtest
Open the project, press F5, look at the title placeholder (pixels crisp, text sharp), press F1.

## Out of scope
Menus, settings UI, gameplay.

## Notes
- Godot AI cannot write `project.godot`; edit it as text or through the editor API, and list changes.
- Keep `Data` access read-only (return duplicates or read-only arrays) so gameplay can't mutate data.
