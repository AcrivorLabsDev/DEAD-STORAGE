# M12: Look and sound pass

**Codex:** GPT-6.2 Sol, Medium · **Depends on:** M11

## Goal
Make it look and sound like a game people stop scrolling for. This is where the trailer comes from.
Check every lighting preset and effect in screenshots at 1280 x 800 and 1920 x 1080 as you tune it;
the human makes the final call on mood and fear.

## Player-facing result
Dusk at the lot glows orange and violet with long shadows; the backroom at night is sick green
fluorescent with rain on the roof. Sounds have weight. The door screech hits.

## Build this
1. **Lighting presets** as resources in `src/world/lighting/` (dusk lot, backroom evening, backroom
   night, lights-out, dawn): sky, ambient, fog, sun angle, tone mapping, exposure, glow. A debug panel
   with sliders for each value that saves back to the preset (so the human can tune live).
2. **Fluorescent tube**: flicker shader and light energy curve (respects "reduce flashing lights").
   Sodium lamp at the lot gate. Rain on the roof (audio) and through the door gap (particles).
3. **PS1 look tuning**: using the M00b shaders and `PsxLook`, tune fog, snap, warp and dither per
   scene (the lot at dusk, the backroom at night) and finalise the defaults. The Accessibility "PS1
   effects intensity" setting still controls all of it. Make sure UI and readable paper are
   unaffected.
4. **Audio pass**:
   - Use the sound ids in `assets/audio/` (rules in AGENTS.md section 7; sources in
     `AUDIO_SOURCES.csv`). Roll-up door open, slam and rattle, padlock and bolt cutters are in
     `sfx/facility/`; some may still be stand-ins the human replaces later under the same name.
   - Music cues from `music/` (`menu`, `auction`, `evening`, `finale`, `credits`, `game_over`): main
     menu theme, dusk auction bed, evening bed, run end. Night has no music: use `ambience/dread_*`
     as the drone, `sfx/scare/*` for the Collector sting, `ambience/birds_dawn` for dawn release.
     Cross-fades between phases. If `music/` is empty, every phase still works without it.
   - Ambience layers per scene, randomised one-shots (dog bark, distant train, building creak).
   - Each cursed item's sound identity; UI sounds (paper, stamp, cash register, receipt print).
   - Simple occlusion: low-pass and volume drop for sounds behind the closed roll-up door.
5. **Juice**: camera shake on door open and manifestations (respects setting), paper rustle on
   clipboard, chute rumble, incinerator whoosh, coin and receipt feedback, subtle vignette on Marks.
6. **Trailer tools** (debug only): free camera (smooth, adjustable speed, roll), hide HUD and arms,
   lock time of day, slow motion 0.25x, freeze night clock, hide subtitles.
7. **Performance pass** at Steam Deck defaults (1280 x 800, internal 640 x 360): profile both scenes,
   fix anything over budget (AGENTS.md section 8).

## Acceptance criteria
- [ ] Lighting presets exist, can be tuned live and saved.
- [ ] Every phase has music and ambience; transitions never cut abruptly.
- [ ] "Reduce flashing lights" and "camera shake 0%" fully disable those effects.
- [ ] Trailer tools work and are stripped from demo and release builds.
- [ ] 60 fps at Steam Deck settings on the lot and in the backroom with 10 cursed items.

## Tests
- Settings hooks (shake 0 means no shake calls reach the camera; flashing setting swaps the curves).
- Audio bus routing for every sound id in data.

## Human playtest
This spec is mostly yours. Tune the lighting until a screenshot of the door moment would make you click.
Capture the first trailer shots with the trailer tools.

## Out of scope
New gameplay.
