# AGENTS.md: rules for the coding agent

You are building **DEAD STORAGE**, a first-person horror storage-auction game, in **Godot 4.8** with
**GDScript**. Read `docs/GDD.md` (v1.1, design frozen) before your first task and the current spec in
`docs/specs/` before every task. Work on **one spec at a time**. If the spec is unclear, stop and ask;
do not guess at design.

---

## 1. Stack

- Godot **4.8** standard build (not .NET). **GDScript only**, no C#, no GDExtension of our own.
- Renderer: Forward+. The game renders into a low-resolution SubViewport (default 640 x 360) that is
  scaled up with nearest filtering. PS1 look comes from our own shaders in `src/render/` (spec M00b),
  controlled by the `PsxLook` autoload.
- Tests: GUT if a GUT release supports Godot 4.8, otherwise our own runner in `tests/` (spec M00).
- Steam: GodotSteam GDExtension (added in spec M14, not before).
- Editor bridge: **Godot AI** (hi-godot) MCP plugin in `addons/godot_ai/`. Editor only, never shipped.
- **Write for Godot 4.8, not older versions.** Before your first task, read Godot's official
  "Upgrading from Godot 4.7 to Godot 4.8" page and use the 4.8 class reference. Do not copy patterns
  from Godot 3.x or early 4.x tutorials or forum posts. One known 4.8 change that affects us: new
  projects ignore controller input while the game window is unfocused (GH-120399); that is the
  behaviour we want, so don't work around it. If 4.8 behaves differently from what you expect, check
  the docs and say so in your summary instead of guessing.

## 2. Folder layout and who owns what

```
/                     Godot project root (project.godot)
AGENTS.md             this file
CREDITS.md            human-maintained; you may add entries when you add a dependency
docs/GDD.md           design source of truth (human edits only)
docs/specs/           one spec per milestone (human edits only)
docs/CHANGELOG.md     you append one entry per finished task (history)
docs/STATUS.md        where the build stands now: you rewrite it at the end of every task, except its
                      "Notes from the human" section, which you never change
docs/playtest/        human playtest notes (read them, don't edit them)
addons/               third-party plugins (do not edit), plus addons/dead_storage_tools/ (yours)
assets/               THIRD-PARTY ART AND AUDIO. READ-ONLY. Never edit, move, rename or delete.
assets/_licenses/     license files for every pack (read-only)
src/                  all game code and scenes (yours)
  autoload/           singletons registered in project.godot
  core/               pure logic, no Node dependencies (RefCounted classes), fully unit-tested
  player/ auction/ backroom/ night/ items/ shop/ meta/ ui/ world/ render/ debug/
data/                 game data as JSON (yours, but values come from the GDD and specs)
tests/                unit tests and the test runner (yours)
tools/                scripts: check.sh, check.ps1, export helpers (yours; copy_audio_picks.py is the human's)
```

Rules:
- **Never modify asset files in `assets/`** (models, textures, audio, fonts, shaders). If an imported
  model needs changes (materials, collision, scale), make an inherited or wrapper scene in `src/`.
  The one exception: you may change Godot's `.import` sidecar files (import settings such as mipmaps,
  compression, loop flags) when a spec asks for it. List every one you change.
  The only other exception is the asset cleanup in M21: there you may `git rm` unused asset files, and
  only files on a list the human has approved in writing ("approved").
- Do not edit `docs/GDD.md`, `docs/specs/`, or `docs/playtest/`. If you think the design is wrong, say
  so in your summary.
- Do not add plugins or dependencies without asking. If approved, add them to `CREDITS.md`.
- `project.godot`: you may change input actions, autoloads, display and rendering settings when a spec
  needs it. List every such change in your summary.

## 3. Architecture

### Autoloads (singletons)

| Name | Job |
|---|---|
| `Events` | Global signal bus. Signals are past tense: `unit_won`, `rule_broken`, `night_ended` |
| `Settings` | Loads, applies and saves player settings (`user://settings.cfg`) |
| `Audio` | Buses (Master, Music, SFX, Ambience, Voice, UI), one-shot SFX, music, subtitles hook |
| `Data` | Loads and validates every JSON file in `data/` at startup; read-only access |
| `RunState` | The current run: seed, week, day, phase, cash, marks, owned tools, items, boxes |
| `Profile` | Meta progression and Collection (`user://profile.json`) |
| `SaveManager` | Saves and loads `RunState` (`user://saves/run.json`) at the start of each phase |
| `SceneRouter` | Scene changes with a fade, loading screen, and phase transitions |
| `Rng` | Seeded random streams: `Rng.stream("auction")` returns a RandomNumberGenerator seeded from run seed + day + stream name |
| `Debug` | Debug menu and console (dev builds only) |

### Principles

- **Game logic lives in `src/core/` as plain classes** (`extends RefCounted`) with no scene or Node
  dependencies: auction maths, rival AI decisions, loot generation, the rules engine, economy, the
  night schedule. Scenes call into these. This is what makes the game testable without a screen.
- **Data-driven.** Items, rules, rivals, units, loot tables, prices and timings live in `data/*.json`.
  No balance numbers hard-coded in scripts. `Data` validates every file on load and fails loudly.
- **Deterministic.** All randomness goes through `Rng.stream(name)`. Same seed, same run.
- **Signals up, calls down.** Children emit signals; parents call methods on children. Cross-scene
  communication goes through `Events`.
- **One phase state machine** in `RunState`: `MAIN_MENU, DUSK, EVENING, NIGHT, DAY_SUMMARY,
  COLLECTOR, RENT, RUN_END`.
- Text the player reads goes through `tr()` with keys in `data/strings/en.csv` (localisation-ready
  from day one).

## 4. Code style

- Follow the official GDScript style guide. **Static typing everywhere** (`var cash: int = 0`,
  typed function parameters and returns, typed arrays `Array[ItemData]`).
- `class_name` on every reusable class. File names `snake_case.gd`, classes `PascalCase`.
- Use `%UniqueName` nodes instead of long `get_node` paths.
- `@export` tunables that a designer would tweak in the editor; balance numbers go in `data/`.
- No `await` inside `_process` / `_physics_process`. No busy loops.
- Comment *why*, not *what*. Every class gets a one-line doc comment (`##`).
- **GDScript is not Python.** Comments start with `#` and doc comments with `##`. Never write
  Python-style `"""docstrings"""` or bare string lines as comments.
- Inner classes: use them only for small private data holders. A script must never extend its own
  inner class; give shared base classes their own file with a `class_name`.
- Treat warnings as errors: the editor output must show no warnings from our code.

## 5. Testing (required)

- Every class in `src/core/` gets unit tests in `tests/unit/test_<name>.gd`.
- Run all checks with `tools/check.sh` (macOS/Linux) or `tools/check.ps1` (Windows). They:
  1. import the project headless,
  2. parse-check every `.gd` file under `src/` and `tests/`,
  3. validate every JSON file in `data/` against its schema,
  4. run all unit tests,
  5. fail if any `.gd` file contains `"""` (see section 4).
- **Do not trust Godot's exit code alone**: headless Godot can exit 0 after script errors. The check
  scripts must scan the output for `SCRIPT ERROR`, `Parse Error`, `ERROR:` and fail if found, and the
  test runner must call `quit(1)` when any test fails.
- A task is not done until the checks pass. Paste the final check output summary in your reply.
- If you change behaviour, update or add tests in the same change.

## 6. Godot AI (editor bridge) rules

- Use Godot AI to build and edit scenes and nodes, wire signals, set up UI, run scenes, read the
  output log and run the test suite.
- **Use screenshots to check your work.** Take screenshots of the editor and the running game through
  Godot AI whenever a change is visual: layout, lighting, UI, text readability, object placement,
  scale. For any "readable at 1280 x 800" criterion, check it in a screenshot at that size.
- Screenshot rules (these keep us inside the asset licenses):
  - Screenshots are only for checking this game during development. Model training is switched off on
    the human's account; never ask to turn it on.
  - **Never capture a view that shows an asset listed in `assets/_licenses/no_ai_inputs.txt`**
    (models whose license forbids any AI input). Hide those nodes first, or check that view by
    describing it to the human instead.
  - Don't save screenshots inside `assets/`. Save any you keep under `docs/screens/` (git-ignored).
- The human is still the final judge of feel, fear and sound. Tell them what to check that a
  screenshot can't show.
- Do not use Godot AI to edit asset files in `assets/` (the `.import` exception in section 2 applies).
- Save scenes after editing them, and say which scenes you changed.

## 7. Content rules (Steam AI disclosure)

- **Never generate player-facing art, audio or music.** Use only files in `assets/`. Never use
  Codex's image generation (`$imagegen`) or any other image, audio or 3D generator, for anything.
- **Simple shapes are allowed.** You may build flat or boxy props from Godot primitive meshes
  (`QuadMesh`, `BoxMesh`, `CylinderMesh`) textured only with files from `assets/`, when a spec names
  them or no model exists: the receipt slip, luggage tags for rule tags, the clipboard, paper notes.
  Text on them comes from our fonts via a `SubViewport`.
- **Missing model?** If a spec needs a model you can't find in `assets/`, use a grey-box placeholder
  node named `PLACEHOLDER_<thing>` and list every placeholder in your summary. Don't search the web
  for assets and don't download anything.
- **Paper and readable text:** paper textures may be downsampled to 128 to 256 px with nearest
  filtering for the PS1 look, but text on tags, lot sheets and receipts is drawn separately at a
  resolution that stays readable on stream (GDD section 11: 28 px minimum at 1080p in inspect view).
  Never bake text into a low-resolution texture.
- **Menus:** plain text in Special Elite over a dark 3D scene. No UI kit, no pixel-art frames.
- **Audio files** live in `assets/audio/<area>/<name>_NN.ogg|wav` (areas: `ambience`, `music`, `ui`,
  `sfx/facility`, `sfx/backroom`, `sfx/handling`, `sfx/tools`, `sfx/night`, `sfx/items`, `sfx/scare`,
  `sfx/collector`). A sound id is the path without `_NN` and extension; it means every numbered
  variant. Play a random variant, never the same one twice in a row; loops pick one per scene. Build
  the list by scanning the folder at startup, so the human can add or delete variants without code
  changes. If an id has no files, warn once and play nothing; never crash. `assets/audio/AUDIO_SOURCES.csv`
  lists each file's source; files marked STAND-IN will be replaced by the human under the same name.
  `music/` may be empty until the human confirms the music is safe for streams: then phases play
  without music. `tools/copy_audio_picks.py` belongs to the human: never run or edit it.
- **Reference images** in `docs/reference/` were chosen by the human. Look at them only to take the
  principle the prompt names (a layout idea, a colour, how dark). Never copy their layout, art, icons
  or text, and never pass them to any generator.
- **Do not write final narrative text** (lore notes, rival barks, Collector lines, tutorial copy,
  lot-sheet flavour). Use text that already exists in the GDD or specs. Where text is missing, put a
  placeholder key in `data/strings/en.csv` with the value `[[WRITE: what this line is for]]`.
  Functional UI labels ("Settings", "Master Volume", "Resume") are fine to write.
- Godot AI screenshots for checking your work are allowed (section 6). Beyond that: never upload
  asset files, or images or audio of them, to any other AI service or image or audio generator; never
  use assets to train or fine-tune anything; never use asset images as a reference to make new art.

## 8. Performance budget

- 60 fps on Steam Deck at the default settings. Backroom under 150 draw calls; auction lot under 250.
- Lights: one shadow-casting light at a time in the backroom (the player's flashlight or the
  overhead tube), others without shadows.
- No per-frame allocations in hot paths; pool repeated objects (boxes, items, subtitle labels).

## 9. Git (you handle all of it)

The human never runs git commands. You do, following these steps exactly.

**Starting a spec**
1. Run `git status`. If there are uncommitted changes you didn't make, stop and ask what to do.
   Exception: the human's notes in `docs/playtest/` and in the "Notes from the human" section of
   `docs/STATUS.md` are expected; keep them and commit them as in step 6.
2. Update main: `git checkout main`, then `git pull`.
3. Create the spec's branch: `git checkout -b mNN-short-name` (for example `m04-auction`,
   `m00b-psx-shaders`). If that branch already exists (a split spec's next part, or resuming), check
   it out instead. One branch per spec, for all its parts.
4. Read `docs/STATUS.md` and run `git tag --list "m*"`. Say which branch you're on in your first
   reply. If a spec STATUS lists as waiting for a merge now has its `mNN-done` tag, mark it done in
   STATUS in your first commit. If the prompt doesn't fit STATUS (a part whose earlier parts aren't
   done, a spec whose earlier specs aren't merged), stop and ask before writing code. Before the
   February demo, the order in the README's "February demo (v0.1) track" table is the right order
   (for example M14 a runs while M08 is between parts a and b).

**While working**
5. Commit each time a piece works, with messages like `m04: rivals fold at 60% of valuation`.
   Run `git status` before every commit and stage only files you meant to change.
6. New playtest notes from the human in `docs/playtest/`, and their edits to "Notes from the human"
   in `docs/STATUS.md`, go into your next commit unchanged.
7. Push the branch at the end of every task as a backup: `git push -u origin <branch>`.

**Finishing a spec**
8. When the checks pass and the acceptance criteria are met, finish your summary with:
   "Ready to merge `<branch>` into main. Reply **merge** after your playtest, or send fixes."
   **Split specs** (`docs/specs/README.md`, "Split specs"): build only the part the prompt names, on
   the spec's branch. A part that isn't the last ends instead with "Part `<x>` of `<spec>` is done and
   pushed to `<branch>`. Playtest it, then start part `<next>` in a new task, or send fixes." Only the
   last part asks to merge, and its acceptance check covers the whole spec.
   **Demo v0.1:** when the prompt says "for demo v0.1", build only the "In v0.1" column of the
   February demo table in `docs/specs/README.md` (and the spec's own "Demo v0.1" line). Acceptance
   criteria about left-out items don't apply yet; list them under "Next" in `docs/STATUS.md` as v0.2
   work. Merge as usual when the v0.1 scope is done. The rest of that spec comes later on a branch
   `v02-mNN-short-name`, tagged `mNN-v02-done` when merged (never reuse `mNN-done`).
9. Fix rounds happen on the same branch, with more commits. **Never merge until the human replies
   "merge".**
10. On "merge": `git checkout main`, `git pull`, `git merge --no-ff <branch> -m "Merge mNN: <spec
    title>"`, run the full checks on main, then `git tag mNN-done`, `git push origin main --tags`,
    and delete the branch locally and on the remote. Report the tag and the merge commit.
11. A bug found after a merge gets its own branch `fix/mNN-short-name` and the same steps, except
    the tag is `mNN-fix-short-name` (never reuse `mNN-done`).
12. Release and hotfix branches near and after launch follow specs M21 and M22.

**Never**
- Commit directly to main (merge commits only), force-push, rebase or reset main, or delete tags.
- Run `git clean`, `git reset --hard` or `git restore` on work you didn't make in this task, unless
  the human asks you to throw work away.
- Use `--no-verify`, change git config, credentials or remotes.
- Resolve a merge conflict by discarding one side. Stop, show the conflict and ask.
- Commit `.godot/`, exported builds, anything in `user://`, `docs/screens/`, or secrets.

**Files and LFS:** binary files (`.glb`, `.gltf`, `.png`, `.jpg`, `.wav`, `.ogg`, `.mp3`, `.ttf`,
`.otf`) go through Git LFS. After adding any, check `git lfs ls-files` lists them. The repo is
private, because the asset licenses forbid redistribution.

**Permissions:** Codex's sandbox has no network by default, so `git pull` and `git push` will ask the
human for approval. Ask once per task, not per command, where you can.

## 10. Definition of done (every task)

1. Every acceptance criterion in the spec is met.
2. `tools/check` passes with no errors or warnings, and visual changes have been checked in
   screenshots (section 6).
3. New logic has unit tests. New tunables are in `data/`.
4. The debug menu (spec M00) has any shortcuts needed to test this feature quickly.
5. `docs/CHANGELOG.md` has a new entry.
6. `docs/STATUS.md` is rewritten for the end of this task (including after fix rounds): Now (spec,
   part, branch, and "waiting for your merge" when that's next), Next, Done, stand-ins and
   placeholders still in the game, known issues, differences from the specs, waiting on the human.
   Under 100 lines. Leave "Notes from the human" exactly as it is.
7. Your final reply contains:
   - **What changed** (short list) and **files touched**.
   - **How to test it** as numbered steps for the human in the editor, including debug shortcuts.
   - **What you checked in screenshots** (one line per view), and **what the human should still
     check**: feel, timing, fear, sound, and any view you couldn't capture.
   - **Known issues** and anything you were unsure about.
   - `project.godot` changes, if any.

## 11. When stuck

- If something needs a design decision, stop and ask with two or three options.
- If the same error survives two attempts, stop and report what you tried.
- Never delete or rewrite large areas of working code to fix a small bug.
