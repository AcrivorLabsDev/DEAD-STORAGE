# DEAD STORAGE: Status

Where the build stands right now. Codex rewrites this file at the end of every task (AGENTS.md
section 10) and keeps it under 100 lines. History goes in `docs/CHANGELOG.md`.

Last updated December 18, 2026 (local)

## Now
- M04 parts a and b are complete on `m04-auction`, waiting for your merge after playtesting.
  New Run, F1 → Open Gravel Hill Test, and F6 on the Gravel Hill scene start Dusk.
- Approach the auctioneer and move up to the door. The 15 s peek leads directly into
  bidding. Press Space or A to bid. Hold P or D-pad Up for 0.5 s to pass.
- The HUD shows the current price, high bidder, next bid, your cash and the auctioneer's call.
  The player holds a paddle while bidding and raises it on an accepted bid. The flashlight is
  off and tool switching is locked until the paddle is put away. Rival bids raise their
  hand-gripped paddles and show a bark subtitle. The door closes with a tagged lock.
  The next lot is walkable, with a fade for distances over 15 m. The final sale fades to Evening.
- During the peek the rivals walk to staggered marks behind the player strip, with sightlines
  through the open door. They look in with the auctioneer and return when the timer ends.
- The player starts 4.3 m from the first scheduled door, facing the bay outside the approach
  trigger. The cast uses the original short steps on the walk to and from the peek.
- The auctioneer supports the clipboard from underneath and sets it aside for the lock cut.
  The player and rivals share a blank paddle with the original wooden handle and purple trim.
- Accessibility shows a live PS1 effects preview. Video → Internal resolution controls pixel
  size. F1 displays FPS alongside the detected display refresh rate.
- Playtest copy is in for all fifteen rival barks, six tenant names and the lot-sheet note.
- F1 has set cash, rival valuations, force rival win and skip to sold, alongside M03's lot
  controls. F9 hides overlays and F10 captures a 1920 × 1080 frame.
- Godot 4.8 Linux checks passed with 79 tests, including the closer spawn, peek clearance,
  short steps, prop grips, blank paddles, the bidding equipment lock and a three-lot run into Evening.
  The 1,000-seed rival suites measured Duke's fold point at 62.59% of valuation and showed
  his advance tell in 903 of 1,000 folds. HUD review is at 1280 × 800 and 720p. The
  1280 × 800 auction sample used 152 world draw calls. Five clean Milestone 1 views are
  under the local `docs/screens/` folder alongside the spawn, clipboard and paddle checks.

## Next
- Playtest M04 and merge it. M05 a adds the backroom and handles delivery of the won boxes.
- Continue unlocks with run saving in M09 b for v0.2.
- Milestone 2 is the demo running through Steam (M14 a).
- Milestone 3 covers everything in v0.1 and the text freeze.
- Target: itch.io the first week of February 2027. Steam when Steamworks allows.

## Done

| Spec | Parts done | Tag | Notes |
|---|---|---|---|
| M00 | All v0.1 scope | `m00-done` | Project boot, data and RNG, developer controls, checks and exports |
| M00b | All v0.1 scope | `m00b-done` | PSX shaders, readable rule tags and playable rendering test |
| M01 | All v0.1 scope | `m01-done` | Menus, settings, rebinding, credits, and 4K UI scaling |
| M02 | All v0.1 scope | `m02-done` | Player, tool poses, device-aware prompts, carrying, and subtitles |
| M03 | Parts a and b merged | `m03-done` | Gravel Hill, seeded lots, peek, lot sheet, screenshot mode |
| M04 | Parts a and b on `m04-auction` | | Seeded rivals, live bids, day flow, Evening handoff |

## Stand-ins and placeholders in the game
- Models: `PLACEHOLDER_TitleBackdrop`, `PLACEHOLDER_ChildDrawing`, and Hollis's
  `PLACEHOLDER_Cooler`.
- The Evening stub shows units won and cash. Delivery and the playable room arrive in M05.
- The auctioneer's chant and the rival barks use subtitles.
- Ten cursed-item stub entries carry asset references, prices and active tags until M07.
- Door cues use the supplied opening and closing recordings capped to the 1.8 s movement.
  The lot sheet uses `paper_02.wav`. Wood footsteps use the existing wood creak.

## Known issues
- Door slats and fence links can alias at a distance at the default internal resolution.
- Godot AI's editor test command discovers no custom suites. The project checker runs them.
- F1's collision overlay draws the player capsule around the camera during noclip.
- Physical controller bidding, Steam Deck, Windows and standalone exports need playtesting.
- On the X11 setup with 144 Hz and 60 Hz displays, the game measured 60 FPS with VSync and
  126 FPS with VSync off. The game frame cap was unlimited.
- The three M02 editor scene saves are backed up on `fix/m02-scene-saves`.

## Differences from the specs
- The cast uses the supplied Quaternius torso idle. Foot placement follows the actor's distance
  along each move. LookAround, Point, Sit, and Duke's step-back are posed on the rigs.
- The flashlight equips and switches on when the cut starts. Tool changes remain available.
- F9 exposes the future Night clock pause state.
- The 35% cursed rate is measured across one-week runs. The ten-item stub pool can run out
  across four weeks. Generation excludes previously assigned cursed IDs.
- The generator accepts a first-run flag for The Little Dancer. Persistent first-run detection
  depends on the future profile implementation.
- The player room uses per-pixel lighting for opaque PSX surfaces with spotlight shadows.
  The shader test retains the M00b vertex-lighting path.
- Continue, Daily Run, Ledger and Collection show availability reasons. Steam integration is in M14.
- Affine warp defaults to zero. The PSX Test slider still controls it.
- GUT has no published Godot 4.8 compatibility entry, so the project uses its GDScript runner.

## Waiting on the human
- M04 five-day playtest, including rival tell readability, countdown pace, bid prices and audio.
- Steamworks onboarding (tax and identity), demo app, Steam store page and itch.io draft page.
- Capsule art and the game icon (`assets/branding/`) for Milestone 1.
- ZapSplat gap sounds (DIRECTIONS.md section 2, "Audio"), before the first door-peek clip.
- Pizza Doggy's answer on Content ID, before any music ships.
- Final v0.1 text review by Milestone 3.

## Notes from the human
- (Write anything Codex should know here. Codex reads this section and never edits it.)
