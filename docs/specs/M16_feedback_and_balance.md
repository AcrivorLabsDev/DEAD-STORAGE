# M16: Demo feedback, balance and the economy simulator

**Codex:** GPT-6.2 Sol, High (simulator); GPT-6.2 Sol, Medium (fixes) · **Depends on:** M15 and a live demo

## Goal
Turn demo feedback and streamer footage into fixes, and prove the full-game economy works before
building weeks 2 to 4.

## Build this
1. **Economy simulator** (`tools/sim/run_sim.gd`, headless), grown from M09's week-1 economy check:
   plays thousands of 4-week runs with bot strategies using the real `src/core` logic (clean-night
   bonus, box wake-ups and breaker trips included):
   - `cautious`: never keeps cursed items,
   - `careful`: keeps up to 2 cursed items a week and always keeps their rules,
   - `greedy`: keeps every cursed item and breaks rules at a 10% chance per rule per night,
   - `hoarder`: leaves cursed boxes unopened until Friday evening (the old exploit; it must earn less
     than `careful` and take more Marks),
   - `random`: random legal choices.
   Outputs CSV and a summary in `docs/balance/sim_<date>.md`: weeks survived distribution, cause of
   death, cash curve, Collector income, rival win rates, average unit profit per size.
2. **Balance targets** (GDD section 9): `cautious` fails week 3 rent in 90%+ of runs; `careful` reaches
   the finale in 40 to 60%; `hoarder` earns less than `careful`; the week-1 soft-lock check still
   passes; `greedy` has the highest average income and the highest death rate. Tune only
   `data/*.json` values to hit them; record changes in `docs/balance/changes.md`.
3. **Feedback triage**: read `docs/playtest/feedback_demo.md` (human collects from the Steam forum,
   Discord, the feedback form and streamer VODs). Fix bugs; implement agreed quality-of-life changes;
   each as its own small task.
4. **Optional local stats** for playtest builds only (off in public builds): a local CSV per run
   (phases, cash, marks, time per phase) that testers can send voluntarily. No network calls.

## Acceptance criteria
- [ ] The simulator runs 10,000 runs in under 5 minutes headless and is deterministic per seed list.
- [ ] Balance targets are met and documented.
- [ ] All demo-blocker and high-priority feedback items are closed or explicitly deferred.

## Tests
- Simulator uses the same code paths as the game (no duplicated rules).
- Bot strategies only make legal moves.

## Human work
Collect feedback, watch VODs (note timestamps where streamers got bored, confused or scared), decide
which changes to make.
