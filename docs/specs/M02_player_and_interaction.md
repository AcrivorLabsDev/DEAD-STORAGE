# M02: Player controller, interaction, carrying and subtitles

**Codex:** GPT-6.2 Sol, High · **Depends on:** M01

## Goal
A first-person player that feels good to move, look, aim a flashlight, interact with things and carry
boxes. Add the subtitle display every later spec uses.

## Player-facing result
In a grey-box test room you can walk, sprint, crouch, turn the flashlight on and off, pick up a box,
carry it, place it on a shelf, and see clear prompts. Subtitles appear for test sounds.

## Build this
1. **Player** (`src/player/player.tscn`, CharacterBody3D):
   - Walk 2.6 m/s, sprint 4.0 m/s (only where `RunState` allows, set per scene), crouch 1.4 m/s
     (camera to 1.1 m from 1.65 m). No jumping. Acceleration and deceleration smoothing.
   - Mouse and controller look with sensitivity, invert and FOV from `Settings`. Pitch clamp ±85°.
   - Head bob (respects setting) and footstep sounds by surface (concrete, gravel, metal, wood) via a
     `surface` metadata on colliders, through `Audio`.
   - `freeze_movement(bool)` and `freeze_look(bool)` for cutscenes and the peek.
2. **Interaction** (`src/player/interactor.gd`):
   - Raycast 2.0 m from the camera centre. Picks the closest `Interactable` in front.
   - `Interactable` component (`src/core`-free node script in `src/world/interactable.gd`): prompt key
     (string id), press or hold (hold time), enabled flag, `interacted` signal.
   - Prompt UI bottom-centre: "[E] Pick up box". Glyph switches between keyboard and controller
     automatically on last input device. Uses current bindings.
3. **Flashlight**: SpotLight3D on the camera with slight lag sway (0.08 s), 25° cone (the upgrade in
   M11 widens it), toggle sound. Casts shadows. Off by default in lit areas.
4. **Carrying**:
   - `Carryable` component: weight class `light | heavy`. Heavy slows walking by 30% and disables sprint.
   - Pick up with interact; the object moves to a hold point in front of the camera (both hands).
   - Place with interact when looking at a `SnapPoint` (shows a ghost preview); drop with `drop`
     (it falls under physics, no throwing). One object at a time.
5. **First-person arms** (Drillimpact arms, from `assets/characters/arms/`) in a separate render layer
   with their own camera FOV so they don't clip into walls. Idle sway, flashlight hold pose.
   Tool slots 1 to 4 (flashlight, stethoscope, thermal, UV); empty slots show nothing.
6. **Subtitles** (`src/ui/subtitles.tscn`): `Audio.play_with_subtitle(stream, text_key, speaker)`;
   stacked lines, speaker name colour, size/background from `Settings`, fade out after duration.
   Directional hint arrows for off-screen sources (optional setting, default on).
7. **Test room** `src/world/test_room.tscn`: concrete floor, a shelf with snap points, 5 boxes
   (light and heavy), a light switch, a gravel patch and a metal plate for footstep testing.
8. Debug menu: noclip toggle, teleport to spawn, spawn a box.

## Acceptance criteria
- [ ] Movement and look feel smooth at 30, 60 and 144 fps (physics-interpolated camera).
- [ ] Sensitivity, invert, FOV, head bob and shake settings all affect the player live.
- [ ] Prompts show the correct key after rebinding, and the controller glyph after using a pad.
- [ ] Boxes can be picked up, carried, placed on snap points and dropped; heavy boxes slow you.
- [ ] Arms never clip through walls.
- [ ] Subtitles show with the right size/background and fade out.
- [ ] Pausing freezes the player.

## Tests
- Interaction target selection (closest in front, ignores disabled, ignores behind walls).
- Carry speed modifiers and the one-object rule.
- Glyph lookup for bound actions on keyboard and controller.

## Human playtest
Walk the test room for 5 minutes with mouse and with a controller. Is look smooth? Does carrying feel
weighty but not annoying? Are prompts readable? Note anything that feels floaty.

## Out of scope
Tools' functions (M06), auction or backroom scenes.
