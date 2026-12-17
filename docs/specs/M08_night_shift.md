# M08: The night shift

**Codex:** GPT-6.3 Astra, Medium (or GPT-6.2 Sol, Extra High) · **Depends on:** M07

**Demo v0.1** (docs/specs/README.md, "February demo (v0.1) track"): everything, with supplies from the evening kit (item 7) instead
of the shop. Ambient events and manifestations only for the 6 v0.1 items plus the generic ones.

## Goal
Midnight to dawn: a clock, scheduled events driven by the items you kept, ambient dread, rule checks,
scripted manifestations and Marks. This is where the horror lives.

## Player-facing result
Punch the clock and the door locks. The wall clock ticks from 00:00 to 06:00 over about 3.5 minutes. The
phone rings, the music box needs winding at 3:00, the breaker trips and you cross the dark room to
reset it, a box you never opened starts thumping, something breathes. Break a rule
and something terrible happens and you take a Mark. Survive to dawn.

## Build this
1. **NightDirector** (`src/night/night_director.gd`) and **NightSchedule** (`src/core/night_schedule.gd`,
   pure logic):
   - At night start, build the schedule from: kept items' rules (timed actions, response events with
     seeded times inside allowed ranges), ambient events from `data/ambient_events.json` (seeded, 4 to 6
     per night, some fake-outs), **at least one breaker trip** (seeded between 00:45 and 04:30, never
     inside a timed-action window), **box wake-ups** (one per unopened box holding a cursed item,
     seeded between 01:00 and 02:30), and fixed beats (00:00 lock, 06:00 dawn; Friday's Collector
     beat at 05:33 is added in M09).
   - **Pacing rule** (GDD 7.2): after building, find every gap longer than 40 real seconds with no
     event and insert a seeded ambient event into it. `data/night.json` holds `max_gap_seconds: 40`.
   - Clock speed from `data/night.json` (35 real seconds per in-game hour). Pauses with the pause menu.
   - Builds a `WorldSnapshot` for the `RuleEngine` at every check and on every relevant change.
2. **Events** (each an entry in `data/night_events.json`, played by an `EventPlayer`):
   phone rings (rings count tracked), breathing heard (directional), drop cloth falls off the mirror,
   overhead lights cut out for N seconds then return, knocking on the roll-up door, radio static,
   footsteps on the roof. Lights-out events update `ZoneMap` (lamps and candles stay lit).
   - **Breaker trip**: a loud clunk, the hum stops, `ZoneMap.power_on = false` (overhead and mains
     lamps dark, candles and the battery lantern lit, freezer still cold). Stays off until the player
     resets the breaker panel (M05). Counts as "the lights go out" for prohibitions until power is back.
   - **Box wake-up**: the box thumps and shifts for about 10 real seconds (positional sound, small
     physics nudges), then bursts open: the cursed item drops to the floor within 1.5 m, its rule tag
     lands face down at a seeded spot in the room (readable once picked up and flipped), and the item
     becomes active (RuleEngine grace from M07 applies). Subtitle the sounds.
3. **Player action and gaze tracking**: `GazeTracker` reports which item the player looks at (camera
   cone 20°, line of sight) and for how long; `ActionLog` records interactions with timestamps. Used for
   prohibitions ("don't look at me when the lights go out", "don't turn your back on me").
4. **Mannequin behaviour** (scripted, no chase): after 4:00, when unseen for longer than its rule
   allows, it is moved to a closer anchor point while out of view, with a creak sound. It never moves
   while seen.
5. **Manifestations** (`data/manifestations.json` + `ManifestationPlayer`): a timeline of steps:
   `lights_off(seconds)`, `play_sound(id, position)`, `move_item(item, anchor)`, `show_silhouette(anchor,
   seconds)`, `camera_shake(amount)`, `flicker(seconds)`, `whisper(subtitle_key)`, `fog(amount)`.
   One per demo item plus 6 generic ones. Each lasts 3 to 8 seconds, then returns control.
   Respect "reduce flashing lights" (replace flicker with a slow dim).
6. **Marks**: a broken rule plays the item's manifestation, adds a Mark (`RunState.marks`), sets the
   item `soured` for the week. Marks show as scratches on the player's wrist (look at your watch with
   `clipboard` held, or in the pause menu). 3 Marks → "Taken" sequence (lights out, a hand on the camera,
   cut to black) → run end screen (stub until M09).
7. **Supplies** (until the shop in M11: demo v0.1 has an evening kit that tops up to 2 candles, 1 salt
   and 1 drop cloth on the backroom shelf each evening, set in `data/economy.json` `evening_kit`): Salt (pour on a zone; blocks the next Mark from an item in
   that zone, once, then the salt line scatters), Candle (lights a zone for 2 in-game hours), Drop cloth.
8. **Dawn** at 06:00: birdsong, grey light through the door gap, door unlocks, **day summary**: cash
   change, rules kept/broken with reasons, Marks, soured items.
9. Wristwatch: hold `clipboard` to raise your wrist and see the time (diegetic) as well as the wall clock.
10. Debug: jump to time, trigger event, trigger manifestation, toggle no-marks (god mode), speed x4.

## Acceptance criteria
- [ ] A night with 0 items plays only ambient events and a breaker trip, and ends at dawn.
- [ ] No night has a gap longer than 40 real seconds without an event.
- [ ] Every unopened cursed box wakes inside its window; a clean box never does.
- [ ] A player who walks straight to the breaker panel can always save a lamp rule in time.
- [ ] A night with all 10 demo items is hard but fair: every rule can be kept by a player who plans.
- [ ] Every manifestation plays, returns control, and never softlocks.
- [ ] Pausing stops the clock, events and manifestations mid-way and resumes cleanly.
- [ ] 3 Marks always end the run; salt blocks exactly one Mark.
- [ ] "Reduce flashing lights" removes all strobe effects.

## Tests
- Schedule determinism and that timed events fall inside their windows.
- Pacing: over 1,000 seeded schedules (0 to 6 items), the largest gap is never above 40 s; at least
  one breaker trip per night and never inside a timed-action window.
- Wake-ups: count, timing and grace; tag placed at a reachable spot.
- Event to RuleEngine integration with simulated actions (kept and broken paths per item).
- Mark counting, soured flags, salt, candle duration.
- A 1,000-night simulation with random legal actions never deadlocks and always reaches 06:00 or Taken.

## Human playtest
Play 5 nights with 2, 3 and 5 items, and one night with an unopened cursed box. Where did you feel
dread? Where did you feel cheated? Was any rule impossible to keep? Was there ever a stretch where
nothing happened? Which manifestation was scariest? Record the best moment.

## Out of scope
Friday Collector and rent (M09), final audio (M12).
