# M03: Storage facility, unit generation and the door peek

**Codex:** GPT-6.2 Sol, Medium · **Depends on:** M02

## Goal
Build Gravel Hill Self Storage at dusk, generate unit contents from the seed, and deliver the
signature moment: the lock cut, the roll-up door screech, and 15 seconds of flashlight.

## Player-facing result
Start a run and you stand in the lot at dusk with the auctioneer. The lock is cut, the door rolls up,
you get 15 seconds to look inside with the flashlight, and you can read the lot sheet.

## Build this
1. **Lot scene** `src/world/facility_gravel_hill.tscn` from the simpleOnes Self Storage kit
   (wrapper scenes only, never edit `assets/`): a row of 6 units, gravel yard, gate, office, a sodium
   lamp, chain-link fence, dusk sky (procedural sky set to dusk colours). Three units are used per day
   (two on Friday); the others stay shut.
2. **Unit generator** (`src/core/unit_generator.gd`, pure logic):
   - Input: run seed, week, day, unit index. Output: `UnitData` (size S/M/L, archetype, previous
     tenant name key, days delinquent, list of `BoxData` with contents, signs, true value,
     `has_cursed: bool`).
   - Archetypes in `data/unit_archetypes.json` (start with 6: `estate`, `hoarder`, `student`,
     `contractor`, `occultist`, `nearly_empty`), each with loot-table weights and sign chances.
   - Box counts and item counts per GDD 6.2 (S 2 to 3 boxes, M 3 to 4, L 4 to 6; L boxes hold 2 to 3
     items). Loot from `data/loot_tables.json` and
     `data/items_normal.json` (start with 40 normal items mapped to asset paths, values per GDD tiers).
   - Cursed placement per GDD 8.4 (35%; L can have two; Monday week 1 has exactly one among the day's
     units, drawn from items tagged `active`; never repeats an item in a run). Uses `Data.cursed_items` (placeholder entries until M07).
   - True value = sum of liquidation values + cursed Collector base price x 0.5.
3. **Unit dressing**: each unit interior has anchor points. Spawn box models (AssetsFactory and
   Dragon1Freak boxes, chosen by box size), 1 to 3 visible "show" items from the contents, furniture
   for the archetype, and **signs** if cursed (scratch marks decal, salt line, upside-down crucifix,
   breath fog particles, child's drawing). Signs appear on 75% of cursed units and on 5% of clean ones.
4. **Door sequence**:
   - Auctioneer walks to the unit, plays a "cut lock" interaction (bolt cutters model), padlock drops.
   - Roll-up door opens (animate the kit's door pivot, 1.8 s), with the door sound (sound id
     `sfx/facility/door_rollup_open`; until the human adds those files, fall back to
     `sfx/facility/door_rollup_slam`) and a small camera rumble (respects camera shake setting).
     Bolt cutters: `sfx/facility/bolt_cutters_cut`; padlock drop: `sfx/facility/padlock_drop`.
   - **Peek**: 15.0 s countdown (from `data/auction.json`), large readable timer at top centre. The
     player is held at the threshold by an invisible wall; flashlight forced on; walking limited to a
     1 m strip in front of the door.
   - When the timer ends, the door stays open and bidding begins (M04). For now, a "Next unit" debug
     button moves on.
5. **Lot sheet** (clipboard, `clipboard` action): a diegetic paper overlay in Special Elite: unit
   number, size, days delinquent, previous tenant, one flavour line (placeholder key). Opening it does
   not pause the peek timer.
6. Debug menu: regenerate current unit, show true value and cursed flag overlay, force cursed, cycle
   archetype, skip peek.
7. **Screenshot mode** (dev builds only; the human needs it for the store pages as soon as the door
   peek and auction work): F9 toggles a clean view (no HUD, prompts, arms, subtitles or debug text, and the night
   clock pauses); F10 saves the current frame as a 1920 x 1080 PNG (nearest-neighbour upscale of the
   640 x 360 image) to `user://screenshots/` with the date and scene in the file name. Don't use F12
   (Steam's screenshot key). M12's trailer tools build on this.

## Data
`unit_archetypes.json`, `loot_tables.json`, `items_normal.json`, `signs.json`, update `auction.json`
(peek seconds, opening bids, increments). Every item entry has `asset_path`; the validator checks the
file exists.

## Acceptance criteria
- [ ] Same seed gives the same units, boxes, items and signs every time.
- [ ] Door opening looks and sounds right; the peek timer is exact and readable.
- [ ] The player cannot step into the unit during the peek.
- [ ] Lot sheet opens and closes instantly and is readable at 1280 x 800.
- [ ] Draw calls in the lot stay under 250.

## Tests
- Determinism of the generator.
- Over 10,000 generated units: cursed rate 35% ± 3%; no item repeats within one simulated run;
  box counts within size ranges; Monday week 1 always has exactly one cursed unit among its three,
  and its item is tagged `active`.
- Normal-loot value per size: average within 10% of GDD section 9 (about $300 / $425 / $750), and the
  10th and 90th percentiles within 15% of the GDD's typical ranges.
- Every `asset_path` in data exists.

## Human playtest
Do 10 peeks. Is 15 seconds tense but enough? Can you spot signs? Does the door moment give you a
chill? Record a clip of the best one.

## Out of scope
Bidding and rivals (M04), delivering boxes to the backroom (M05).
