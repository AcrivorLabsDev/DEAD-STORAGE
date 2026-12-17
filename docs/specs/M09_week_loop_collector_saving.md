# M09: The week loop, the Friday Collector, rent and saving

**Codex:** GPT-6.2 Sol, High · **Depends on:** M08

**Demo v0.1** (docs/specs/README.md, "February demo (v0.1) track"): parts a and c only. Run saving (item 5, part b) waits for v0.2:
the demo is one sitting of about 45 minutes. Settings and the Profile (`tutorial_done`, items
delivered) still save. Continue stays hidden on the main menu.

## Goal
Tie the days into a week and the weeks into a run: Friday's Collector, Saturday's rent, run end, and
saving so a run survives quitting. **After this spec the game has a complete playable week (the
vertical slice).**

## Player-facing result
Play Monday to Friday. On Friday night at 05:33 the Collector knocks at the hatch and buys your cursed
items, paying more for the ones you kept clean longest. At dawn Saturday you pay rent or get evicted. Quit any time and Continue from the start of the
phase you were in.

## Build this
1. **Phase machine** in `RunState`: `DUSK → EVENING → NIGHT → DAY_SUMMARY → (next day DUSK)`; on Friday
   `NIGHT` includes the Collector; after Friday `DAY_SUMMARY → RENT → next week or RUN_END`.
   Friday has 2 units (GDD 5).
2. **The Collector** (`src/night/collector.gd`): at 05:33 Friday, three knocks at the hatch; the night
   clock pauses while the hatch is open; the hatch opens to darkness and a gloved hand (scripted). The
   player places cursed items on the hatch tray; each is paid
   `base x 0.5` if soured, else `base x (1 + 0.25 x min(clean_nights, 4))` (base rolled from the item's
   range by seed; clean nights from M07's tracking; GDD 7.3). The receipt slip lists each item with
   its clean nights and the total. Items leave. Lines are placeholder keys. Rules of delivered items
   end immediately. When the hatch closes the clock resumes and dawn comes about 15 real seconds later.
   Unopened boxes can't go on the tray.
3. **Rent** screen at Saturday dawn: rent for the week from `economy.json`; pay automatically if cash
   allows (show the paper notice), else **Evicted** run end.
4. **Run end** screen (basic): cause (Taken / Evicted / Completed), weeks survived, total Collector
   income, items delivered, seed code. Return to main menu. Full summary card in M19.
5. **SaveManager**: save `RunState` (including RNG stream states, boxes, items, zones, item states,
   marks, soured flags, tools, supplies, history) to `user://saves/run.json` at the start of DUSK,
   EVENING and NIGHT. Write to a temp file then rename (crash-safe). `version` field with a migration
   hook. Continue loads the latest. A corrupt save is renamed `.bad` and Continue is disabled with a
   message. One run slot.
6. **Demo flag**: if the `demo` feature tag is set, after the week 1 rent screen show the demo end
   screen (placeholder: "Thanks for playing", a Wishlist button that will open the store page in M14,
   Quit, Main Menu).
7. **Profile**: record items delivered per item id, best week reached, runs played.
8. **Week-1 economy check** (`tests/unit/test_week1_economy.gd`, headless, uses only `src/core`):
   simulate 2,000 seeded week 1s with a bot that only buys clean units, bidding up to 80% of a noisy
   estimate (±30%) of each unit's normal-loot value against the real rival logic, sells everything at
   once, and pays rent. Target from GDD 9: pays week 1 rent in at least 95% of runs; starts a dusk with
   less than $25 in fewer than 2%. If it fails, report the numbers and suggest `data/` changes; don't
   change GDD numbers yourself. M16's simulator grows out of this.
9. Debug: jump to Friday night 05:30, set day, set marks, save now, load save, corrupt save (test).

## Acceptance criteria
- [ ] A full week plays from Monday dusk to Saturday rent without debug tools.
- [ ] Collector payouts match the formula (clean-night bonus, x2.0 cap); soured items pay half base.
- [ ] Friday ends with no dead air: dawn arrives about 15 real seconds after the hatch closes.
- [ ] The week-1 economy check passes.
- [ ] Rent passes or evicts correctly.
- [ ] Quitting and Continuing at each phase restores the exact state, including item positions and
      RNG (same events happen at night after reload).
- [ ] Corrupted saves never crash the game.
- [ ] With the `demo` tag the game ends after week 1.

## Tests
- Phase sequencing for a simulated week (including Friday's 2 units).
- Collector payout, clean-night bonus and soured maths (0 to 5 clean nights, soured with bonus).
- Save/load round trip equality for a large `RunState`; version migration from a fake v0.
- Temp-file-and-rename saving.

## Human playtest: the vertical slice check
Play a full week twice, start to finish, as a player would. Write in `docs/playtest/vertical_slice.md`:
the most fun moment, the most boring moment, the scariest moment, how long the week took (target 45
to 50 minutes), and whether you wanted to play week 2. **If the door peek and the cursed reveal aren't fun yet, fix them before M10.**

## Out of scope
Meta progression and shop (M11), finale and later weeks' content (M18).
