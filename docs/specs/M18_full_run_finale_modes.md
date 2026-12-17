# M18: The full 4-week run, Route 9, finale, Endless and Daily Run

**Codex:** GPT-6.2 Sol, High (GPT-6.3 Astra, Medium for the finale if Sol struggles) · **Depends on:** M17

## Goal
Turn the week loop into a full 4-week run with escalation, a second facility, an ending, and the
modes that keep players coming back. (Lakeside Mini-Storage is the free update, M22.)

## Build this
1. **Escalation by week** (weeks 1 to 4): rent table (GDD 9), cursed frequency (+3% per week, capped at 50%), unit size mix
   shifts larger, rival roster by week, night event intensity tiers in `data/escalation.json`.
2. **Facility**: **Route 9 Climate Control** (weeks 3 to 4): indoor hallway units with roll-up
   doors, buzzing lights. Built from the simpleOnes kit plus Pizza Doggy pieces, with its own lighting
   preset and ambience. Gravel Hill stays weeks 1 to 2. Build the facility schedule as data
   (`data/facilities.json`) so the update can add Lakeside without code changes.
3. **Finale** (GDD 13): on Friday of week 4 the last unit's lot sheet shows the player's chosen name
   (asked at run start, default "You") and no rival bids. It is delivered after the week 4 rent is
   paid: an extra evening to open and place its items, then the finale night. Its contents: the 3
   highest-paid items the player sold to the Collector, plus up to 3 items whose rules they broke
   (most recent first), each with all its rules; 3 to 6 items in total, topped up with unseen cursed
   items if needed. Surviving to dawn plays the "Paid in Full" ending (credits roll, Collector's last
   line). Story lines are human-written keys.
4. **Endless mode** (unlocked after finishing a run): continues past week 4 with rent x 1.35 per week,
   rotating facilities, an Endless high score in Profile.
5. **Daily Run**: one seeded week (Monday to Friday plus the rent check), seed from the UTC date; one
   attempt per day counted for the record (unlimited practice); score is cash left after rent (0 if
   Evicted or Taken); result card with date. Optional Steam leaderboard if the human wants it.
6. **Unlock rules** (GDD section 10): facilities and rivals appear by progress, not purchase.

## Acceptance criteria
- [ ] A full 4-week run plays start to end, including the finale and ending, in about 3 to 3.5 hours.
- [ ] A clean player (no broken rules) still gets at least 3 finale items.
- [ ] Endless and Daily work and save their own records.
- [ ] Simulator updated for the 4-week run and finale still meets balance targets.

## Tests
- Escalation tables applied per week; facility schedule; Daily seed from date (timezone safe);
  finale item selection from a recorded run history (sold, broken, top-up, cap of 6).

## Human playtest
Two full runs to the ending, one clean and one messy. Does week 4 feel different from week 1? Is the
finale a climax or a slog in both?
