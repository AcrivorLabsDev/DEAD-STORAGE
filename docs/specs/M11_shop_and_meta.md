# M11: The shop, upgrades and meta progression

**Codex:** GPT-6.2 Sol, Medium · **Depends on:** M10

**Demo v0.1** (docs/specs/README.md, "February demo (v0.1) track"): not included. This whole spec is v0.2 work. When you build it,
replace v0.1's `start_tools` thermal scanner and the evening kit with the shop.

## Goal
Let the player spend money in a run (tools, upgrades, supplies) and spend Receipts between runs
(the Ledger), so each run feels different and progress carries over.

## Player-facing result
Pick up the catalog phone in the backroom to buy a thermal scanner, UV lamp, battery lantern, wide-beam
flashlight, salt, candles and drop cloths. After a run, earn Receipts and spend them in the Ledger on
the main menu for permanent unlocks.

## Build this
1. **Catalog** (`src/shop/`): a diegetic catalog book on the workbench plus the phone. Opening it shows
   pages with item art (use the 3D model in a small viewport), price, one-line description key, buy
   button. Prices and stock from `data/shop.json` (GDD section 9 numbers). Purchases are immediate and
   deducted from cash; tools appear in the tool slots; supplies go to a supply crate by the door.
   Can be used in the evening only.
2. **Upgrades**: Battery lantern (a placeable light: lights the zone it sits in all night, is not
   affected by the light switch or breaker trips, feeds `ZoneMap` like a candle that never runs out;
   one per run), Wide-beam flashlight (+40% cone angle).
3. **Receipts** at run end: `floor(collector_income / 100) + 3 x weeks_survived`, shown on the run end
   screen and added to `Profile.receipts`.
4. **Ledger** screen (main menu): unlock list from `data/ledger.json` (GDD section 10), costs, owned
   state, buy confirm. Unlocks apply at the start of the next run.
5. **Collection** screen (basic list for now): discovered items with name and how many delivered.
6. Debug: give receipts, reset profile, unlock all.

## Acceptance criteria
- [ ] Every shop item can be bought once or many times as designed and works immediately.
- [ ] Receipts are awarded correctly and persist; Ledger unlocks apply to new runs only.
- [ ] Profile file survives restarts and handles corruption like the save file.

## Tests
- Purchase validation (cash, evening only, stock limits).
- Receipts formula and Ledger unlock application.
- Profile round trip.

## Human playtest
Three short runs. Is there something worth buying every week? Is any unlock a must-buy that makes
the others pointless?

## Out of scope
Full Collection UI (M19), new items.
