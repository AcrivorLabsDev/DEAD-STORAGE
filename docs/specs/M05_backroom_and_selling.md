# M05: The backroom, hauling and selling

**Codex:** GPT-6.2 Sol, Medium · **Depends on:** M04

## Goal
The evening loop: boxes arrive, you carry them, open them on the workbench, and turn junk into cash
through the chute, while zones and lighting are tracked for the rules engine to come.

## Player-facing result
After the auction you're in your backroom. Won boxes sit on the pallet next to the workbench. You
carry one over, open it, look at each item, drop normal items down the chute for cash, burn things
you don't want, store things on shelves, and punch the clock to end the day.

## Build this
1. **Backroom scene** `src/world/backroom.tscn` (Pizza Doggy interiors, wrapper scenes): stations from
   GDD 6.1 with snap points: pallet **next to the workbench, two steps away** (12 box slots; extra boxes stack
   beside it), workbench (1 box slot + 1 item slot), chute,
   incinerator, Shelf A top/bottom, Shelf B top/bottom, steel locker (2 slots), chest freezer
   (1 slot), drain, light switch, **breaker panel** (far wall by the alley door, about 6 m from the
   workbench; GDD 6.1), catalog phone (stub), punch clock, Collector hatch (closed until M09).
   Desk lamp on Shelf A (a normal lamp for now; it becomes "Never-Off" when that item is owned).
2. **ZoneMap** (`src/core/zone_map.gd`, pure logic): zones with base properties
   (`enclosed, cold, high, low, wet, facing_wall_capable`) and **computed** `lit`/`dark` from light
   sources (overhead on/off, lamps, candles) with a coverage table in `data/backroom_zones.json`.
   API: `zone_of(item_id)`, `properties(zone_id)`, `capacity_left(zone_id)`, `move(item_id, zone_id)`.
3. **Arrival**: fade in; boxes from `RunState.won_units` spawn on the pallet, labelled with unit number.
4. **Opening** (scanning comes in M06): place a box on the workbench, hold interact to cut the tape
   (box cutter), items appear one at a time on the bench (`ItemData` → item scene from `asset_path`,
   wrapped with collision and a `Carryable`).
5. **Inspect view**: interact on an item to inspect (rotate with mouse/stick, zoom), see its name and
   a price tag with its liquidation value. Back to exit.
6. **Chute**: drop an item in → cash added (`RunState.cash`), receipt slip sound and a floating "+$45"
   on the chute's display. Cursed items bounce back (flag check; full behaviour in M07).
7. **Incinerator**: place item inside, hold interact (1.0 s) to burn; confirm prompt if value ≥ $60.
8. **Storage**: items placed in zones update `ZoneMap`; capacity limits enforced with a clear prompt
   ("Freezer is full").
9. **Light switch** toggles the overhead tube (with a flicker on start) and updates `ZoneMap`.
   **Power**: `ZoneMap` has a `power_on` flag. With power off, the overhead tube and every mains lamp
   are dark whatever their switches say; candles and the battery lantern are not affected; the
   freezer stays cold. The breaker panel's "reset" interaction (hold 1 s) turns power back on. Nothing
   trips the breaker yet (M08 does); a debug button does.
10. **Punch clock**: hold interact → end evening. Until M08 exists, go to a simple day summary and then
    the next day's auction. Unprocessed boxes stay on the pallet (they persist).
11. **HUD**: cash, week/day, phase name (top-left, compact).
12. Debug: spawn box of archetype X, give $1,000, toggle all lights, list zone contents.

## Acceptance criteria
- [ ] Won boxes always arrive and are labelled by unit.
- [ ] Every item in a box can be inspected, sold, burned or stored.
- [ ] Cash changes are exact and logged in `RunState.history`.
- [ ] Zone capacities and lit/dark properties update correctly when lights or items change.
- [ ] Unprocessed boxes persist into the next day.
- [ ] Backroom stays under 150 draw calls.

## Tests
- ZoneMap: lit/dark for every combination of overhead, lamp and power; capacities; moves.
- Chute payouts and rejection of cursed flags.
- RunState item and box serialization.

## Human playtest
Process a full day's haul (4 to 6 boxes). Time it: does the evening fit in about 3 minutes? Is
sorting still fun on the fifth day in a row?
Is the inspect view satisfying? Is it obvious what each station does without text?

## Out of scope
Scanning tools (M06), cursed item rules (M07), night (M08), shop (M11).
