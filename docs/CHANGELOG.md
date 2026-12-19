# DEAD STORAGE Changelog

## December 16, 2026 — M00 Project setup and foundation, demo v0.1

- Added the placeholder title at 640 × 360 with nearest-neighbor world scaling and a native-resolution
  UI layer.
- Registered the foundation autoloads, desktop and controller inputs, audio buses, and developer
  overlay. F1 opens the overlay with render counters, seed, data reload and collision debugging.
- Added validated starter economy, auction, night and seed-word tables, plus isolated, repeatable
  random streams and shareable seed codes.
- Added a GDScript unit runner, Linux and Windows check scripts, and demo and release export presets
  for both platforms.
- Removed the screenshot exclusion-list workflow from the project instructions and prompt template.

## December 17, 2026 — M00b Our own PSX shaders, demo v0.1

- Added clip-space vertex snap, affine UVs, vertex lighting and distance fog, and a 15-bit Bayer
  colour pass for the low-resolution world viewport.
- Added cached material overrides for imported surfaces and a separate draw order for readable paper.
- Added validated look defaults and a PSX test room with live tuning, render counters and a
  standard-material comparison. The F1 debug menu on the title opens the test.
- Added tests for intensity mapping, material variants, shared resources, and restored overrides.

## December 17, 2026 — M00b playtest fix

- Set the demo's default affine warp strength to zero after the first playtest. The developer slider
  still supports live comparisons, and changing PS1 intensity restores the demo's zero setting.

## December 17, 2026 — M00b flashlight playtest fix

- Brightened the shader test room's flashlight and reduced its distance falloff so mid-room props
  are easier to see while the corners outside the beam stay dark.

## December 17, 2026 — M00b merged for demo v0.1

- Merged the approved PSX shaders and test room into main, including the brighter test flashlight
  and zero affine warp by default. Milestone tag `m00b-done`.

## December 17, 2026 — M01 Main menu, pause menu and settings, demo v0.1

- Added a controller-ready title, seed entry, pause menu, controls reference, credits and licence
  viewer. New Run enters PSX Test in developer builds until Dusk exists.
- Added all five live settings tabs, tab resets, a brightness calibration, and a timed resolution
  and window-mode confirmation.
- Added keyboard/mouse and controller rebinding with conflict swaps, versioned settings, and
  backup of corrupt files. Added tests for the settings file, volume curve and bindings.
- Added title ambience and menu click sounds from the existing audio library.

## December 17, 2026 — M01 4K UI playtest fix

- Scale menus, focus outlines, and dialogs from the 1280 × 800 canvas so the text
  remains readable at 4K. Keep Native world rendering tied to the actual window size.
- Add a regression test for UI scale and the independent world render resolutions.
- Added the supplied Kenney crosshair and input prompts packs for later milestones.

## December 17, 2026 — M02 Player, interaction, carrying and subtitles, demo v0.1

- Added the physics-interpolated player, live look and accessibility settings, surface footsteps,
  a shadow-casting flashlight, and a separate first-person arms viewport for the demo tool slots.
- Added press and hold interactions, the Kenney crosshair and device-aware prompts, one-box
  carrying, heavy movement penalties, shelf placement previews, and physics drops.
- Added stacked subtitles with optional source arrows, a player test room, and F1 shortcuts for
  noclip, teleport, box spawning, subtitles, and camera shake.
- Added tests for ray occlusion and range, hold cancellation, carrying, shelf slots, glyph lookup,
  and subtitle settings and expiry.

## December 17, 2026 — M02 player playtest fixes

- Routed captured mouse motion through the presentation window so it reaches the player.
- Aimed the flashlight along the view, stowed it while carrying, and reframed the carry
  pose to keep the shoulders below the screen.
- Added larger, visibly distinct heavy boxes and weight-specific pickup prompts.
- Made Show Collision Shapes draw live outlines, including for boxes spawned during play.

## December 17, 2026 — M02 flashlight grip follow-up

- Mounted the flashlight inside the right-hand grip using a closed-finger pose and an adjusted
  wrist. Verified that the lens still faces forward when the hand returns after carrying.
- Reproduced the noclip sphere effect with Show Collision Shapes enabled. The wireframe is
  the player capsule viewed from inside, with the rectangular test room visible beyond it.

## December 17, 2026 — M02 stethoscope and thermal scanner follow-up

- Normalized the supplied stethoscope and thermal scanner in scene wrappers and moved the
  held props below the aiming line. Added a regression test for their equipped dimensions.
- Verified wheel cycling in both directions, the empty slot, and movement and look with
  the scanner selected in the Linux Player Test room.

## December 17, 2026 — M02 one-handed tools and grip follow-up

- Hid the free arm for equipped tools and restored both arms for box carrying.
- Fitted the stethoscope stem inside the curled fingers and posed the scanner upright in
  the right hand. Verified the scanner grip returns after dropping a box.

## December 17, 2026 — M02 scanner fingers and stethoscope selection

- Fitted the four fingers around the outside of the thermal scanner handle and added
  regression coverage for the finger pose, thumb, and return to flashlight.
- Hid the stethoscope and arms in the walking view and added a lower-left equipped label.
  The stethoscope model remains available for the future workbench scan view.

## December 17, 2026 — M02 merged for demo v0.1

- Merged the approved player, interaction, carrying, tool presentation, and subtitles into
  main under milestone tag `m02-done`.

## December 17, 2026 — M03 part a, Gravel Hill lot and seeded units

- Built a walkable six-bay exterior with gravel, the kit office and chain-link gate, a sodium
  lamp, and a procedural dusk sky. Added the Gravel Hill entry and viewpoints to F1.
- Added deterministic unit generation, six archetypes, forty normal items, and ten cursed-item
  stubs. Each run assigns cursed items without replacement and reserves Monday's teaching item.
- Added data validation for item assets and generator references, plus a 10,080-unit simulation
  covering cursed and sign rates, contents and prices.

## December 18, 2026 — M03 part a Gravel Hill playtest fixes

- Restored preview sprint and the stethoscope HUD label. The flashlight binding also responds
  with Shift held.
- Matched office collision to its facade and added collision for the bin, two bollards and lamp
  post. Removed the flickering road tiles from the gravel yard.
- Computed PSX fog at each surface pixel and extended the outdoor fog distance. Opted the office
  out of vertex snapping to keep its sign stable.

## December 18, 2026 — M03 part a tool switching while sprinting

- Number keys and both scroll directions switch equipment with Shift held. Added input regression
  coverage for all three paths.

## December 18, 2026 — M03 part a merged

- Merged the Gravel Hill lot, seeded unit generator, and approved playtest fixes into main.

## December 18, 2026 — M03 part b, door peek and lot sheet

- Dressed scheduled bays from their seeded contents and archetype, with box variants, displayed
  items, furniture, and cursed signs.
- Routed developer New Run to Gravel Hill. Added the auctioneer's lock cut, lock drop, 1.8 s
  roll-up, and 15 s flashlight peek constrained to the threshold.
- Added the Special Elite lot sheet, F1 preview controls, F9 clean view, and F10 1080p PNG export.
- Covered the peek timer, clipboard, threshold, and deterministic previews in the project tests.
  Reduced the lot sun to two shadow splits and measured 181 visible-plus-shadow draw calls at peak
  across 50 views.

## December 18, 2026 — M03 walk-up and door playtest fixes

- Start the cut when the player approaches under their own control. Start the peek
  when they reach the threshold after the door opens.
- Mounted the lock and latch on the curtain, kept the dropped lock on the ground,
  and turned the auctioneer toward the player after the door opens.
- Released the threshold at zero and replaced the solid row collision with walls
  so the player can walk into the open unit. Capped the opening cue at 1.8 s while
  the source recording awaits editing.

## December 18, 2026 — M03 sprint and bay layout playtest fixes

- Restored sprint in Gravel Hill's normal flow. Moved storage dressing to the sides and back
  and removed imported prop collision shapes. The bay walls and peek barrier still work.
- Verified the new local opener and both remaining local paper variants in the editor.

## December 18, 2026 — M03 prop hitboxes and peek controls

- Added fitted hitboxes to boxes, display items, and furniture along the bay perimeter.
- Equipped the lit flashlight once on approach. The player can toggle the beam and switch tools
  throughout the peek, and their selection carries through the countdown.
- Pinned the lot-sheet cue to `paper_02.wav`.

## December 18, 2026 — M03 merged

- Merged the approved Gravel Hill door peek, lot sheet, screenshot tools, and playtest fixes.

## December 18, 2026 — M03 playtest audio follow-up

- Recorded the human's final audio edits for M03. Added the dedicated roll-up opening WAV and
  removed the long newspaper variant. The lot sheet still uses the short page turn.

## December 18, 2026 — M04 part a auction logic

- Added the ascending auction model with size-based openings, price bands, countdowns, passing,
  and winner-only settlement. Remaining balances carry into the following lot.
- Added validated profiles for Marlene, Duke, and Hollis, with seeded valuations, reaction delays,
  bid limits, and tell events. Added unit tests and 1,000 replayed simulations per rival profile.

## December 18, 2026 — M04 part b live auction day

- Connected the Gravel Hill peek, bid and pass input, countdown HUD, tagged padlocks and
  automatic lot progression. The final lot fades to the Evening stub with wins and cash intact.
- Staged the auctioneer and three rivals, reused the Quaternius idle on the Mixamo rigs,
  and added paddle gestures, tells, chant subtitles and placeholder barks.
- Added F1 cash, appraisal and settlement controls and a three-lot regression test.

## December 18, 2026 — M04 playtest copy

- Wrote four bid lines and a win line per rival, six tenant names and the lot-sheet note.

## December 18, 2026 — M04 paddle, peek choreography and display playtest fixes

- Added the first-person paddle and a raise animation on accepted bids.
- Relaxed the cast's shoulders and retargeted the Quaternius walk. Rivals approach the open
  bay outside the player strip, then walk back to bid. The auctioneer looks into the bay.
- Added a live PS1 preview in Accessibility and the display's reported refresh rate to F1.

## December 18, 2026 — M04 grip and movement playtest fixes

- Reposed the first-person bid around the forearm, moved rival paddle handles into their palms,
  and curled their fingers around the grips.
- Switched off the beam and locked equipment while the player holds a paddle. The prior tool
  and beam state return after settlement.
- Planted the cast's supporting feet through each step and moved the rivals behind the player
  strip with sightlines through the doorway.

## December 18, 2026 — M04 stride and clipboard follow-up

- Increased the cast's step length and adjusted hip height to keep the longer steps planted.
- Corrected the direction of the finger curl on all three paddles and aligned the handles
  with the palms. Posed the auctioneer's clipboard in his left hand at waist height.

## December 18, 2026 — M04 final playtest polish

- Restored the cast's original short steps and moved the starting position to 4.3 m from
  the first scheduled bay, facing its entrance.
- Set the auctioneer's clipboard on his open palm so the fingers rest under the board.
- Used a shared blank, off-white paddle for the player and all rivals.

## December 18, 2026 — M04 paddle material follow-up

- Brought back the stock wood handle and purple rim on the player and rival paddles. Covered
  the printed number with the atlas's blank face color and softened the finish.

## December 18, 2026 — M04 merged for demo v0.1

- Merged the approved live auction and rival playtest changes into main. The `m04-done` tag
  marks Milestone 1 with a full Gravel Hill auction day through the Evening handoff.

## December 18, 2026 — M05 part a, backroom and workbench

- Added the 6 × 8 m workshop and routed the end of the auction into Evening with numbered box
  deliveries, 12 pallet slots and overflow stacks.
- Added workbench placement, a hold-to-cut action, one-at-a-time item reveals, and an inspect view
  with rotation, zoom, item names and liquidation prices.
- Added the Evening HUD, validated zone capacities and light coverage, and F1 tools for box
  archetypes, cash and zone contents. Cash changes from purchases and the cash shortcut are logged.
- Added tests for the auction handoff, the workbench loop, zone state, item and box snapshots,
  overflow, and debug cash. Included the two saved M04 scenes in a separate commit.

## December 19, 2026 — M05 part a merged

- Merged the approved backroom and workbench implementation into main, including the two
  omitted M04 scene saves. Part b continues on `m05-backroom`.

## December 19, 2026 — M05 part b, selling, storage and day handoff

- Connected the liquidator and incinerator. Sales pay the rolled price and record the
  transaction. The chute ejects cursed items. Valuable burns require confirmation.
- Enabled the shelves, locker, freezer and drain with capacity checks. Connected the
  overhead switch, desk lamp and hold-to-reset breaker, with F1 light and breaker controls.
- Added the punch clock and Day Summary, then returned to the next auction with labelled
  boxes and remaining items carried over.
- Preserved the saved backroom scene. Added coverage for payouts, rejection, burn
  confirmation, storage and lighting, inventory round trips, and station reach from the aisle.

## December 19, 2026 — M05 workshop editor save

- Reloaded and saved the workshop in Godot with the tested station positions.
