# M17: Content pass 2 (full game)

**Codex:** GPT-6 Luna, High for data; GPT-6.2 Sol, High for new rule types and rivals; Ultra effort only if you split the item list into independent batches · **Depends on:** M16

## Goal
Grow from a demo to the launch game's content (GDD 15): 24 cursed items, new rule variants, item
sets, three new rivals, 150+ normal items and new manifestations. The other 16 items come in the free
update (M22).

## Build this
1. **14 new cursed items** (total 24). The human decides the list (name, concept, asset) in
   `docs/content/cursed_items_full.md`; implement them in data with interactions and manifestations.
2. **New rule variants** (about 8) as new types or parameters, for example:
   - `feed` (place a coin or food item in a dish at a time),
   - `sound` (keep the radio playing / keep silent: no running, no dropping items),
   - `count` (must be with exactly N other items of a category),
   - `facing` (must face the door, or must never face the player),
   - `chain` (a rule activates only if another item is present),
   - `burn_curse` (burning this item gives a Mark; it must be delivered).
   Each new type needs RuleEngine support, tests, and clipboard display.
3. **Item sets**: `set_id` on items; delivering 2+ items of a set on the same Friday pays +25%
   (data driven). Set membership shows on the tag with a small symbol.
4. **New rivals** (GDD 5.3): Sister Agnes (refuses cursed units; walks away), Ray Okafor (electronics,
   points at units), The Thin Man (week 3+, bids only on cursed units, 20% wrong). Rival roster rules:
   3 rivals per day chosen by week and facility.
5. **Normal items**: 150+ total, new archetypes (`collector`, `musician`, `family_estate`,
   `crime_scene` (cleaned), `prepper`), new show items and signs.
6. **Manifestations**: one per new item plus 6 new generic ones.
7. Data validation and distribution tests updated.

## Acceptance criteria
- [ ] 24 cursed items, all validated and reachable in a 4-week run.
- [ ] Every new rule type tested (pass, fail, edges) and readable on the clipboard.
- [ ] Simulator (M16) still hits balance targets with the new content.

## Human work
Design the 14 items and write all their text (tags, lore, barks) yourself.
