# M07: Cursed items and the rules engine

**Codex:** GPT-6.3 Astra, Medium (or GPT-6.2 Sol, Extra High if Astra isn't on your plan) · **Depends on:** M06

**Demo v0.1** (docs/specs/README.md, "February demo (v0.1) track"): only 6 of the 10 items: The Little Dancer, Party Line, Last
Breath, Margaret, Stand-In and Never-Off, with only the interactions they need. Mr. Ashby, The Long
Look, Biscuit and Yes/No (and their facing, cover, cold and shelf interactions) wait for v0.2.
The RuleEngine and its tests still cover every rule type in GDD 8.1.

## Goal
The heart of the game: cursed items with handwritten rule tags, a data-driven rules engine that
judges whether each rule is kept, and the item interactions rules ask for.

## Player-facing result
Opening a box can reveal a cursed item with a tag tied to it. You read its rules, decide where to
put it, cover it, hang it, wind it, or burn it. A "Tonight's rules" page on your clipboard lists every
rule you're responsible for.

## Build this
1. **Data** `data/cursed_items.json` with the 10 demo items from GDD 8.3: id, name key, asset path,
   Collector price range, tags (e.g. `breathing`; `active` on The Little Dancer, Party Line and Last
   Breath, GDD 8.3), peek sign ids, rules (list), manifestation ids,
   interactions it supports. Rule schema:
   ```json
   {"id": "doll_dark", "type": "placement", "text_key": "rule.doll_dark",
    "requires": {"zone_property": "dark"}, "check": {"mode": "continuous"}}
   ```
   Types and required fields per GDD 8.1: `placement` (zone property or not), `state` (item state
   value, time range), `timed_action` (action id, time, window minutes), `response` (event id, action
   id, window seconds or rings), `prohibition` (forbidden player action, condition), `separation`
   (no other cursed item in the same zone).
2. **RuleEngine** (`src/core/rule_engine.gd`, pure logic):
   - Input: a `WorldSnapshot` (in-game time, item zones, zone properties, item states, player action log
     since last check, events fired).
   - `evaluate(snapshot) -> Array[RuleResult]` with `KEPT, BROKEN, PENDING`, the rule id, item id and a
     reason key (for the summary screen and debug).
   - Check modes: `continuous` (every in-game 10 minutes and when relevant state changes),
     `at_time`, `on_event`, `during_window`.
   - Grace: a rule can't be broken in the first 30 real seconds after its item becomes active (the
     start of the night, or the moment its box wakes, GDD 7.2). Rules about light (`lit`/`dark`
     placement, lamp `state` rules) can't be broken in the first 15 real seconds after a power cut.
     The `WorldSnapshot` carries `power_on`, `seconds_since_power_cut` and each item's
     `active_since`.
   - Night bonus tracking: for each item, whether tonight is a **clean night** (out of its box from
     00:00, no rule broken; GDD 7.3). Expose it for the Collector (M09).
   - Pure and deterministic. No scene access.
3. **Item interactions** (components in `src/items/`): `Coverable` (drop cloth on/off),
   `Windable` (hold interact 2 s, plays melody), `Lidded` (open/close), `Hangable` (on wall hooks,
   toggle face wall), `Wearable` (gas mask: hold to put on, screen overlay, breathing filter),
   `Answerable` (phone: pick up, listen; while the voice talks, show a **[Speak]** prompt; pressing it
   plays the player character's line and logs the action `speak`; hanging up before the caller does
   also logs `speak`; the call ends by itself after 8 to 15 real seconds; **never use the
   microphone**), `Lamp` (on/off, feeds `ZoneMap`).
4. **Rule tags**: a paper tag mesh tied to each cursed item with the rules in Caveat Bold, rendered to a
   texture (SubViewport) at a resolution readable in inspect view; inspect shows the tag large.
   Tag text comes from `data/strings/en.csv` keys; the GDD's draft lines are placeholders the human
   will rewrite.
5. **Clipboard page** "Tonight's rules": all kept items, their rules, their current zone, and a
   tick/cross for rules that can be checked right now (placement, separation, state). Readable on stream.
6. **Chute and incinerator**: the chute rejects cursed items (bang, item pops back). Burning a cursed
   item removes it and its rules; the tag curls in the flames (particles); a short whisper sound.
7. **Collection hook**: first time an item is opened, `Profile.discover(item_id)`.
8. Debug: spawn any cursed item, print rule evaluation, force a rule to break, show zone properties.

## Acceptance criteria
- [ ] All 10 demo items exist with tags, interactions and rules from the GDD.
- [ ] Every rule type has pass and fail cases that behave as written.
- [ ] The doll + lamp + mirror clash from GDD 8.2 is solvable and the engine agrees.
- [ ] The clipboard page is correct after every move, light change and interaction.
- [ ] Chute rejects cursed items; incinerator removes them and their rules.

## Tests (this spec needs many)
- One test file per rule type, covering edges: time window boundaries (2:44, 2:45, 3:15, 3:16),
  ring counts, zone property changes mid-check, both grace periods (item active, power cut).
- Party Line: answering then pressing [Speak] breaks the rule; hanging up early breaks it; staying
  on the line silent keeps it.
- Clean-night flag: kept clean, broken, and woken mid-night (never clean that night).
- Clash scenarios: 5 hand-made layouts with expected results.
- Separation with 0, 1 and 2 other cursed items in a zone.
- Determinism: same snapshot sequence gives the same results.

## Human playtest
Open each of the 10 items with debug. Read every tag on screen at arm's length and in inspect: is it
readable? Arrange 4 items at once: is it a fun puzzle or a chore?

## Out of scope
The night clock, events and manifestations (M08). Rule text final wording (human).
