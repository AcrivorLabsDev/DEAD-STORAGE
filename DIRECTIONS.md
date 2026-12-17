# DIRECTIONS: building DEAD STORAGE from zero to launch

Written December 16, 2026 for you, the human. Read this file once from top to bottom, then come back
to the section you need. Codex never reads this file; it reads `AGENTS.md`, `docs/GDD.md` and the spec
you give it.

**The design is frozen (GDD v1.1).** Don't change the GDD or specs while building, however tempting.
Collect ideas in `docs/playtest/ideas.md` and decide on them at two points only: the M09 vertical
slice check and demo feedback (M16). Any change then gets a dated line in GDD section 17.

---

## 0. What's in this pack and where it goes

```
dead-storage/                 <- your Godot project folder and Git repo
  AGENTS.md                   <- Codex reads this automatically
  DIRECTIONS.md               <- this file (for you)
  CREDITS.md                  <- the credits file we made earlier
  tools/copy_audio_picks.py   <- yours, not Codex's: copies the picked sounds out of your pack zips
  docs/
    GDD.md                    <- the game design (source of truth)
    STATUS.md                 <- where the build stands; Codex rewrites it every task. Read it first
                                 when you come back after a break
    specs/README.md           <- spec index with model, effort and parts
    specs/M00 ... M22         <- one spec per milestone
    playtest/                 <- your notes (create it; Codex reads, never edits)
```

---

## 1. One-time setup

### 1.1 Install
1. **Godot 4.8** standard build (not the .NET build) from godotengine.org.
2. **Git** and **Git LFS** (`git lfs install` once).
3. A **private** GitHub repository (your asset licenses forbid sharing the files publicly).
   GitHub's free LFS storage is small and your assets are large: either buy an LFS data pack or keep a
   second backup of `assets/` on an external drive. Never make the repo public.
4. **uv** (Python runner that Godot AI needs). Install command is in the Godot AI readme.
5. **Codex** (desktop app, IDE extension or CLI), signed in with your ChatGPT account.
6. Optional: **Blender** for quick model fixes (like the logo removal we did).

### 1.2 Privacy settings (do this before any AI touches the project)
- **Model training must stay off** in Codex and in ChatGPT (Data controls). This is now a license
  condition: Pizza Doggy allowed Codex to see his assets in screenshots on the condition that they are
  never trained on, and Vuena's and simpleOnes' licenses forbid AI training too. Check the setting is
  still off after app updates.
- Godot AI telemetry off: set the environment variable `GODOT_AI_DISABLE_TELEMETRY=true` (or use the
  opt-out in the Godot AI dock).

### 1.3 Create the project
1. Create the folder `dead-storage/`, open Godot 4.8, **New Project** in that folder, renderer
   **Forward+**.
2. Close Godot. Copy `AGENTS.md`, `DIRECTIONS.md`, `CREDITS.md` and the `docs/` folder into it.
3. Create the asset folders (section 2) and copy your downloads in (GLB versions only).
4. The one-time git setup is yours (after this, Codex handles git): install Git LFS, create a
   **private** repository on GitHub, then in the project folder run `git init`, `git lfs install`,
   `git lfs track "*.glb" "*.gltf" "*.png" "*.jpg" "*.wav" "*.ogg" "*.mp3" "*.ttf" "*.otf"`,
   make the first commit on `main`, add the remote and push. Make sure `git push` works from your
   terminal without asking for a password (sign in once with GitHub's `gh auth login`), so Codex can
   push too. (M00 will add the full `.gitignore` and `.gitattributes`.)
5. Open the project in Godot and let it import everything (this can take a while).

### 1.4 Godot AI
1. Install **Godot AI** from the Godot Asset Store (AssetLib tab) into `addons/godot_ai/`.
   Enable it: Project > Project Settings > Plugins > Godot AI.
2. In Editor Settings, set `godot_ai/mcp_client_scope` to `project` (so the setup only affects this
   project), then press **Configure** next to **Codex** in the Godot AI dock. Restart Codex.
3. Always **launch Godot from the project folder** so the configuration lands in the right place.
4. **Screenshots are on.** Codex checks its visual work by taking screenshots of the editor and the
   running game through Godot AI. Three conditions keep this inside the licenses:
   - Training stays off (section 1.2).
   - Save Pizza Doggy's reply (screenshot or copy of the message, with the date) as
     `assets/_licenses/pizza_doggy/ai_permission_2026-12-16.png` (or `.txt`). If anyone ever asks,
     that's your proof.
   - Open each Sketchfab model page (bolt cutters, thermal scanner, UV lamp, stethoscope) and look
     for a **NoAI** tag. Sketchfab's terms forbid NoAI models being used as inputs to AI, and that
     includes screenshots. List any that have it, one file path per line, in
     `assets/_licenses/no_ai_inputs.txt` (create the file even if it's empty). AGENTS.md tells Codex
     never to capture a view showing those models. Also skim the license files of the packs you
     haven't fully read (Elbolilloduro, Polite Paintings, Neko Ninja Labs, FaultyMcNulty) for any
     line about AI, and add matches to the same file.
5. To update the plugin, use the dock's Update button. Don't extract a new version over the old one.

### 1.5 Codex defaults
In `~/.codex/config.toml`:
```toml
model = "gpt-6.2-sol"
model_reasoning_effort = "medium"
```
Change model or effort per task:
- in a session: `/model` (picks model and effort),
- or when starting: `codex -m gpt-6.2-sol -c model_reasoning_effort=high`.

Effort names in the app vs config: Light = `low`, Medium = `medium`, High = `high`,
Extra High = `xhigh`, then Max and Ultra. Your plan decides what you can pick: on Plus, Astra may only
offer Light and Medium.

**Turn off image generation.** Codex can generate images, which your asset licenses and your "no AI
art" story can't allow. Run `codex features list`, find the image generation feature, and turn it off
with `codex features disable <its name>` (this writes to your `config.toml`). AGENTS.md bans it too.

---

## 2. Asset folder structure

Put every pack under `assets/`, grouped by what it is in the game, not by who made it. Each pack keeps
its own subfolder so licenses stay traceable. Copy each pack's license file into `assets/_licenses/`.

```
assets/
  _licenses/
    no_ai_inputs.txt        asset paths Codex must never capture in screenshots (one per line)
    pizza_doggy/            Game Asset License Agreement.pdf, ai_permission_2026-12-16 (his reply)
    simpleones_storage/     LICENSE.txt
    vuena_horror_props/     license file from the download
    elbolilloduro_characters/ license text from the page (save as txt)
    faultymcnulty_props2/   license text from the page (save as txt)
    polite_paintings/       license text
    neko_flashlight/        LICENSE.txt
    sketchfab/              one txt per model with the credit line (bolt cutters, thermal, UV, stethoscope)
    fonts/                  OFL.txt (Caveat), LICENSE.txt (Special Elite)
    audio/                  Sonniss, Ovani, Kenney license files; Pizza Doggy's Content ID reply;
                            UATaudio's Freesound page (CC BY 3.0); your ZapSplat licence PDF
    ui/                     Kenney (CC0), SunGraphica (CC BY 4.0) license text
    paper/                  TextureCan and Screwy Lightbulb (CC0) license text
  environment/
    storage_facility/simpleones/       Self Storage Facility Kit (GLB folder)
    backroom/pizza_doggy_mega1/        PSX Mega Pack (GLB)
    backroom/pizza_doggy_mega2/        PSX Mega Pack II (GLB)
    backroom/pizza_doggy_bunkers/      only if you use it
  props/
    cursed/vuena/                      PSX Retro Horror Props Kit (GLB)
    cursed/faultymcnulty/              Horror Props Free Pack 2 (music box, phone, bear, board, mask)
    cursed/polite_paintings/           107 paintings (GLB)
    loot/assetsfactory_boxes/          Free Realistic Cardboard Boxes
    loot/dragon1freak_boxes/           PSX Cardboard Boxes
    tech/pizza_doggy_tech/             PSX Tech (scanner screens, panels, gauges)
    tools/bolt_cutters/                SaukrDev bolt cutters
    tools/stethoscope/                 Sketchfab stethoscope
    tools/thermal_scanner/             thermal_scanner.glb (the logo-free one)
    tools/uv_lamp/                     Sketchfab UV flashlight
    tools/flashlight/                  Neko Ninja Labs flashlight
  characters/
    rivals/elbolilloduro/              auctioneer.glb, marlene.glb, duke.glb, hollis.glb (demo);
                                       ray.glb, thin_man.glb, agnes.glb (later). Converted from FBX
                                       with convert_characters.py; only the ones you use
    arms/drillimpact/                  PSX First Person Arms
  animations/
    quaternius_ual2/                   Universal Animation Library 2 (GLB)
  textures/
    pizza_doggy_textures1/             PSX Textures
    pizza_doggy_textures2/             PSX Textures II
    polyhaven/                         downscaled to 128 px before copying
    paper/texturecan/                  plain cardboard (364), folded A4 (464), newsprint (526)
    paper/screwy_lightbulb/            optional: 6 paper photos (uneven lighting; TextureCan first)
  ui/
    kenney_input_prompts/              button icons: keyboard/mouse, Xbox, PlayStation, Steam Deck
    kenney_crosshair/                  pick one small dot for the aim point
    sungraphica_icons/                 black-and-white icons for the shop catalog and tool slots
  fonts/
    special_elite/                     SpecialElite-Regular.ttf
    caveat/                            Caveat variable or Bold/SemiBold .ttf
  audio/                               filled by tools/copy_audio_picks.py (see "Audio" below)
    ambience/                          loops: rain, wind, hum, fire, radio static, clocks, dawn, dread
    music/                             menu, auction, evening, finale, credits, game over
    sfx/facility/  sfx/backroom/  sfx/handling/  sfx/tools/
    sfx/night/  sfx/items/  sfx/scare/  sfx/collector/
    ui/                                move, click, confirm, back, paper, stamp, coins, text tick
    AUDIO_SOURCES.csv                  every file's pack, original name and license (the script writes it)
  branding/                            from your artist: icon.png (256 x 256) and icon.ico only
```

Rules for this folder:
- Only copy what you'll use. The Pizza Doggy bundle is huge; start with the packs listed above.
  This matters for GitHub: free accounts get 10 GiB of Git LFS storage, and deleting files later
  doesn't give that storage back (GitHub keeps every version). Codex removes unused files before
  launch (M21), but that only shrinks the game build, not your GitHub storage.
- Use the **GLB** version of every model. Delete FBX/OBJ copies after copying, to save space and
  avoid confusion.
- Never rename files inside a pack after Godot has imported them (it breaks references). If you must,
  rename inside the Godot FileSystem dock, which fixes references.
- **Audio:** don't copy sounds by hand. The script below pulls the picks out of your pack zips and
  names them by what they do (`knock_wood_01.ogg`). Numbered files are variants of one sound; the
  game plays a random one.
- **No UI kit.** Menus are plain Special Elite text over a dark scene. Paper props (receipt, luggage
  tag, clipboard) are built by Codex from simple shapes with your paper textures; don't hunt for
  models of them.
- **Reference images** go in `docs/reference/` (not in `assets/`). Crop screenshots from the Game UI
  Database (gameuidatabase.com) or your own play to the one element you want, name them
  `ref_<game>_<thing>.png`, and say in the prompt what to take from each. Attach with `codex -i`.

### Audio

About 290 sounds are picked from the packs in your Downloads folder (Pizza Doggy's Echoes, ROT,
Rust & Blood and Mystery Package 7; Ovani's Sound FX Starter Pack; Kenney Impact Sounds; Sonniss GDC
2026 parts 1, 2, 4 and 5; one Freesound file). The rest come from ZapSplat.

1. Install ffmpeg once: `sudo apt install ffmpeg`.
2. Check the packs are all found: `python3 tools/copy_audio_picks.py --check`
   (it looks in `~/Downloads`; add `--downloads <folder>` if they're elsewhere).
3. Copy: `python3 tools/copy_audio_picks.py --assets <path to your assets folder>`. It reads the zips
   in place, cuts long recordings into seamless loops, and never overwrites an existing file.
4. **Listen to everything before your first git commit** (LFS storage doesn't come back after a
   delete). Delete what you don't like; keep at least one file of each name. The ones I couldn't
   judge from a file name: `night_exterior_*`, `backroom_tone_*`, `freezer_hum_*`, the `slide_*`
   sounds used for the chute and hatch, and the music.
5. Music boxes: keep a `music_box_melody_*` only if the tune isn't a well-known song (a famous tune can
   draw copyright claims on streams).
6. **ZapSplat:** subscribe to Premium for one month, download the WAVs in the table below by hand
   (ZapSplat doesn't allow scripts or bots), rename each to the file name in the table and drop it in
   that folder. Where a stand-in already has that name, your file replaces it. Rerun the script
   afterwards: it adds your files to `AUDIO_SOURCES.csv`, never overwrites them (not even with
   `--force`) and doesn't bring back files you deleted. Save your ZapSplat licence PDF in
   `licenses/audio/`.
7. **Music and Content ID:** ask Pizza Doggy (comment on the ROT or Echoes itch page) whether his
   music is registered with YouTube Content ID. Keep `music/` only once he says no, and save his reply
   in `licenses/audio/`. Streamers getting claims would kill your marketing.
8. If `sfx/facility/door_rollup_slam_01.wav` is still the UATaudio file at launch, keep its CC BY
   credit (already in CREDITS.md); if you replaced it, delete that credit.

ZapSplat gaps (paths under `assets/audio/`; get 2 or 3 takes of each where it says `_01..03`):

| File names | ZapSplat search |
|---|---|
| `sfx/facility/door_rollup_open_01..03.wav` | roller shutter door open; garage door roll up manual |
| `sfx/facility/door_rollup_slam_01..03.wav` | roller shutter door close slam |
| `sfx/facility/door_rollup_rattle_01..03.wav` | roller shutter rattle; metal shutter shake |
| `sfx/facility/padlock_open_01..03.wav`, `padlock_close_01..02.wav` | padlock unlock; padlock snap shut |
| `sfx/facility/bolt_cutters_cut_01..03.wav` | bolt cutters cut padlock; bolt cutters chain |
| `sfx/facility/gate_01.wav` | chain link gate open (optional) |
| `sfx/handling/box_pickup_01..03.wav`, `box_drop_01..03.wav` | cardboard box pick up; cardboard box put down |
| `sfx/handling/box_slide_01..02.wav` | cardboard box slide concrete |
| `sfx/handling/box_open_01..03.wav`, `tape_rip_01..03.wav` | cardboard box flaps open; packing tape rip off box |
| `sfx/handling/box_rummage_01..03.wav` | rummage through box of items |
| `sfx/backroom/fluorescent_on_01..02.wav` | fluorescent light tube switch on flicker |
| `sfx/backroom/punch_clock_01.wav` | time clock punch card |
| `sfx/backroom/freezer_open_01.wav`, `freezer_close_01.wav` | chest freezer lid open; chest freezer lid close |
| `sfx/backroom/locker_open_01..02.wav`, `locker_close_01..02.wav` | metal locker door open; metal locker door close |
| `sfx/items/phone_ring_01..02.wav` | old rotary telephone ring bell |
| `sfx/items/match_strike_01..03.wav` | match strike ignite |
| `sfx/items/salt_pour_01..02.wav` | salt pour; sand pour on floor |
| `sfx/items/planchette_slide_01..02.wav` | wood sliding on wood board |
| `sfx/items/watch_tick_01.wav` | wristwatch ticking close (optional) |
| `sfx/night/scratch_01..03.wav` | scratching on wood; fingernails scratching cardboard |
| `sfx/collector/leather_creak_01..02.wav` | leather glove creak |
| `ui/receipt_print_01..02.wav` | receipt printer printing; till receipt tear |
| `ui/cash_register_01.wav`, `ui/cash_count_01..02.wav` | cash register drawer open; counting cash notes |
| `ui/pencil_write_01..03.wav`, `ui/clipboard_01.wav` | pencil writing on paper; clipboard clip |
| `ambience/rain_roof_01.wav` | rain on metal roof interior (loop) |
| `ambience/lamp_buzz_01.wav` | street lamp buzz; sodium lamp hum |

---

## 3. How every milestone runs

### 3.1 The loop
1. **Open Godot** (from the project folder) so Godot AI is live.
2. **Start Codex** in the project folder with the model and effort from `docs/specs/README.md`.
3. **Send the prompt** (template below). Codex creates the spec's branch itself (AGENTS.md section 9).
4. Let it work. Answer its questions. When it asks to run `git pull` or `git push`, approve it (its
   sandbox has no network by default). Don't interrupt mid-task unless it's clearly going wrong.
5. **Read its summary.** It must include "How to test it" steps, a passing `tools/check` result and
   the branch it pushed.
6. **Run the checks yourself**: `tools/check.ps1` (Windows) or `tools/check.sh` (macOS/Linux).
7. **Playtest** using the spec's "Human playtest" section. Write notes in `docs/playtest/mXX.md`.
8. **Fix round**: give Codex your notes as one message ("Fix these, in this order: …").
9. **Merge**: when the acceptance criteria are all ticked and you're happy, reply **merge**. Codex
   merges into main, tags it (`m03-done`), pushes and deletes the branch. You never type git commands.

### 3.2 Prompt template
```
Read AGENTS.md, docs/STATUS.md, docs/GDD.md and docs/specs/M03_facility_and_peek.md.
Implement M03 completely. Start with the git steps in AGENTS.md section 9.
Follow AGENTS.md (tests, data in data/, check visual work with screenshots,
never capture assets listed in assets/_licenses/no_ai_inputs.txt, no edits to assets/).
Before coding, give me a short plan (files you'll create, order of work). Then build it.
Finish with the summary format from AGENTS.md section 10.
```
For split specs, name the part instead: "Implement part b of M08 (see Split specs in
docs/specs/README.md)." Start every part in a new Codex task. Before the February demo, add "for demo
v0.1" ("Implement M06 for demo v0.1"), so Codex builds only the "In v0.1" column of the February
demo table.

### 3.3 Split the big specs
Big specs run as parts, one Codex task each, all on the spec's branch. The list of which specs to
split and what goes in each part is in `docs/specs/README.md` ("Split specs", and the Parts column).
Playtest at the end of every part; only the last part asks you to merge.

### 3.4 Choosing model and effort
The table in `docs/specs/README.md` is the starting point. Rules of thumb:
- **GPT-6.2 Sol** is the default for almost everything.
- **High** for systems with many edge cases (player controller, auction AI, scanning, saving, Steam).
- **GPT-6.3 Astra, Medium** for the two hardest systems (rules engine M07, night shift M08). If Astra
  isn't on your plan, use **Sol, Extra High**.
- **GPT-6 Luna, High** for data entry and string work (adding 60 items to JSON, translations files).
- **GPT-6.1 Terra** if you want help writing store text or reviewing your own written strings
  (remember: AI-written text that players see may need disclosing on Steam).
- **Escalate** only when a task fails twice: Medium → High → Extra High, or Sol → Astra. Don't start at
  Max or Ultra; they cost a lot and rarely help. Ultra only helps when a task splits into independent
  parts (like batches of items).

### 3.5 When Codex goes wrong
- Same error twice: stop it and say "Throw away everything since the last commit on this branch."
  Codex does the git part. Then retry with a smaller task or one effort level higher.
- It changes things outside the spec: reject them ("Undo changes to X; only do the spec").
- It says it's done but the checks fail: paste the failing output and say "Not done; fix this".
- Stuck on a design question: bring it to me (Claude) with the spec and the question.

---

## 4. Playtesting solo (until you invite friends)

- Codex checks layout, lighting and readability in screenshots. Your job is what a screenshot can't
  show: feel, timing, fear and sound.
- Play each milestone the way the spec's "Human playtest" says, and always write notes in
  `docs/playtest/mXX.md` using three headings: **Bugs**, **Feels wrong**, **Ideas**.
- **Record yourself** (OBS) at every milestone. Rewatch the next day: you'll spot boring stretches you
  didn't notice while playing. Those clips also become your social posts.
- **Fresh-eyes trick**: wait a day before judging anything scary. Fear fades on the third try; judge
  the first try in your recording.
- At the **M09 vertical slice check**, be honest: if the door peek and the cursed reveal aren't fun,
  fix them before M10. Everything after depends on them.
- **Time your week** with a stopwatch at M09 and again at M15. Target: 45 to 50 minutes, and no
  stretch at night where nothing happens. If it runs long, cut boxes and waiting, never the door peek.

---

## 5. Your writing jobs (don't hand these to AI)

Codex leaves `[[WRITE: …]]` placeholders for every line of story and flavour. Write them yourself:
rule tags, item names, lore notes, lot-sheet flavour lines, rival barks, Collector lines, hints.
- The item names, rival names and rule lines in the GDD are **drafts I (Claude) wrote**. Rewrite them in
  your own words before release, or Steam may count them as AI-generated content you must disclose.
- Codex writing your code doesn't need disclosing (Valve's January 2026 rules exempt code assistants),
  but read the AI questions on the Steamworks content survey carefully when you submit.
- Write rule tags short (under 9 words each), concrete and readable aloud. Streamers read them out.
- **Deadline for demo v0.1: the text freeze at milestone 3** (README). That's every line for the
  6 v0.1 items, 3 rivals, the Collector, the lot sheets, the hints, the photosensitivity warning and
  the end screen. Start now; the demo build refuses to export while any `[[WRITE]]` is left.

---

## 6. The plan: the February demo, then launch

No time estimates here on purpose: build in the order of `docs/specs/README.md` ("February demo
(v0.1) track") and do each job below when you reach its stage. Steam facts this plan is built around
(December 2026):
- **Your Steamworks onboarding** (tax and identity) can take up to 45 business days. Steam steps wait
  for it, so the demo goes out on **itch.io first** either way.
- **February 2027 Next Fest is cancelled.** The next one is June 14 to 21, 2027 (register by April
  25), and a game only gets one Next Fest.
- **Valve's reviews are slow**: store pages and builds can take up to 12 business days. Before every
  build review you must play the build through the Steam client for at least 5 minutes. Once a build
  has passed review, you can upload new builds without another review.
- A game can be released 30 days after its $100 fee is paid, and only after its Coming Soon page has
  been up for 2 weeks. A demo released before the game needs the game's Coming Soon page to be live.

| Stage | Build | Your jobs | Steam and itch.io |
|---|---|---|---|
| **Now** | Setup, M00, M00b, M01 | **Order the capsule art** (all sizes in section 7; "no AI" in the contract); it's needed at milestone 1. Reserve "DEAD STORAGE" on YouTube, TikTok, X, Bluesky, Reddit and Discord. Start writing (section 5): names and rule tags for the 6 v0.1 items. | Finish the Steamworks onboarding. Make the itch.io page as a draft. Write the store description. |
| **Player, facility, auction** | M02, M03, M04 | Write barks, Collector lines, lot-sheet lines. ZapSplat month: the door sounds first. | |
| **Milestone 1:** door peek and auction work | | 5+ screenshots with the screenshot mode. Set up the Discord. Post the first door-peek clip (vertical video). | If Steamworks allows: submit the store page; publish Coming Soon the day it's approved. |
| **Backroom, tools, items, night** | M05, M06, M07, M08 a | Write hints and the end screen. List 50 to 100 horror creators who play indie horror demos, small and mid-size first, with their contact emails. | |
| **Milestone 2:** a demo build runs through Steam | M14 a | | When onboarding and the store page allow: upload the demo build, play it 5+ minutes through Steam, submit it for review. |
| **The rest of the night and the week** | M08 b to d, M09, M10, M12 | Record gameplay for the trailer. A clip a week. | Fill in the demo's store page (reuse the capsules). |
| **Milestone 3:** everything in v0.1 | | **Text freeze.** Pick the release day now. Email your creator list: the date, and an early download if they want it, no posting before release. | |
| **Final stretch** | M13, M15 | Three full playthroughs, a controller-only one and Steam Deck settings. Send early builds to creators who said yes. Cut a 30 to 60 second trailer, door in the first 5 seconds. | Upload the final builds to every store that's ready. |
| **Release day** | Demo v0.1 out | Post everywhere. Stream it yourself. | itch.io page public. Steam demo released if approved, otherwise the day it is; then send the "demo is out" notice to wishlisters. |
| **First two weeks** | Hotfixes, then v0.2 | Answer every video and comment. Collect feedback. | Push fixes to both stores. When the Steam page goes up, add its link to `data/links.json` and the itch.io page. |
| **Two weeks after release** | | **Decide: hit or not yet** (`docs/specs/README.md`, "After the demo"). | |
| **Hit** | v0.2, then fast 1.0 | Freeze the 1.0 text early and order translations (Simplified Chinese first). Announce the release date once the content is locked. | Submit the full build well before the date. $9.99 with a 10 to 15% launch discount. |
| **Not yet** | v0.2 as a demo update, then the rest of the index | Improve what players struggled with. Keep the clips going. | **Register for Next Fest by April 25** (June 14 to 21); launch after it. |
| **After launch** | M22 | Patch fast. Thank every creator who covered it. | Free updates: Route 9 and Lakeside, more items. |

Being honest: the first week of February is a target, not a promise. If the build isn't ready, the
README says what to cut and when to move the date instead of shipping something broken. And no plan
makes a hit certain: the demo's job is to find out early and cheaply whether creators pick it up.

---

## 7. Steam and itch.io checklist (human-only jobs)

**Capsule art order** (send this list to the artist):
- Store: header capsule 920 x 430, small capsule 462 x 174, main capsule 1232 x 706, vertical capsule
  748 x 896, page background 1438 x 810 (optional).
- Library: library capsule 600 x 900, library header 920 x 430, library hero 3840 x 1240 (no text),
  library logo (transparent PNG, up to 1280 wide and 720 tall, title only).
- App icon 184 x 184 (JPG), and a 256 x 256 PNG plus `.ico` for the game's own icon: put those two in
  `assets/branding/`. Keep the capsule files out of the repo.
- Keep the title out of the top-left corner of the header and small capsules: Steam puts a demo
  banner there.

**Steam**
- [ ] Steam Direct fee paid for the game; a free demo app created and linked to it.
- [ ] Store page: the capsules, 5+ screenshots from the screenshot mode, short description (lead with
      the door and the rules), tags (Horror, Psychological Horror, Simulation, Roguelite,
      First-Person, Atmospheric, Retro, PS1), system requirements from `docs/system_requirements.md`,
      English only for now, published as Coming Soon.
- [ ] Content survey: answer the AI questions truthfully (code assistance only, if you rewrote all
      text) and the mature content questions for what's really in the game.
- [ ] Controller support: claim only what your controller-only playthrough proved.
- [ ] Demo app: builds from `tools/build`; play 5+ minutes through Steam before every review
      submission.
- [ ] v0.2: achievements in Steamworks with the ids from `data/achievements.json`; Steam Auto-Cloud
      paths from `docs/steam_setup.md`.
- [ ] Only if the demo isn't a hit yet: Next Fest registration by April 25.

**itch.io**
- [ ] Page (draft until release day): free download, Windows and Linux, screenshots, the Steam wishlist link
      at the top, a line on getting past the Windows SmartScreen warning.
- [ ] `butler` installed and logged in (steps in `docs/steam_setup.md`, written in M14).
- [ ] AI disclosure: no AI graphics or sound.
- [ ] Early builds for creators: a restricted page or download keys.
- [ ] When the full game launches: the itch.io price matches Steam's.

**The name**
- [ ] No Steam game is called DEAD STORAGE right now. Before you announce, search the US trademark
      database (USPTO) for it in video games, and think about filing; a trademark lawyer can tell you
      whether it's worth it. Clones can copy the idea but not the name.

---

## 8. Things never to do

- Never turn model training on, in Codex, ChatGPT or any other AI tool that sees the project.
- Never upload your purchased assets (or images or audio of them) to image or audio generators or any
  AI service other than Codex working on this game.
- Never make the repo public or share the `assets/` folder.
- Never let Codex generate art, audio or story text for the shipped game.
- Never skip the checks before merging.
- Never launch without playing the full build yourself, start to finish, on the exact Steam build.
- Never submit a build for Steam review without playing it through Steam for 5+ minutes first.

---

## 9. Quick reference

| Task | Command |
|---|---|
| Run all checks | `tools/check.ps1` or `tools/check.sh` (set `GODOT` to your Godot path first) |
| Start Codex with a model | `codex -m gpt-6.2-sol -c model_reasoning_effort=high` |
| Switch model mid-session | `/model` |
| Start a spec (branch included) | Send the prompt; Codex creates the branch |
| Merge a finished spec | Reply **merge** to Codex after your playtest |
| What's done, what's next, what's still fake | Open `docs/STATUS.md` |
| Tell Codex something for every future task | Write it under "Notes from the human" in `docs/STATUS.md` |
| Throw away work since the last commit | Tell Codex: "Throw away everything since the last commit on this branch." |
| Build demo and full | `tools/build.ps1` or `tools/build.sh` (after M14) |
