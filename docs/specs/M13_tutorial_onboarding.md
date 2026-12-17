# M13: Tutorial and onboarding

**Codex:** GPT-6.2 Sol, Medium · **Depends on:** M12

**Demo v0.1** (docs/specs/README.md, "February demo (v0.1) track"): items 1, 2, 3, 5 and 6. Brightness calibration on first launch
(item 4) waits for v0.2; the setting itself already exists in M01. The first-run hints skip tools
and items that v0.1 doesn't have (UV lamp, shop).

## Goal
A first-time player (and their viewers) understands the whole loop by the end of Monday without a
wall of text. Returning players can skip it.

## Player-facing result
Monday of the first run teaches through short, well-timed hints and one guaranteed cursed item. The
first broken rule gives a warning instead of a Mark.

## Build this
1. **HintSystem** (`src/ui/hints/`): data-driven hints in `data/hints.json`: id, trigger (event or
   state), text key, show once, priority, max on screen 1. Hints show as a short paper note in the
   bottom-left with the relevant key glyph. Respects the "Show hints" setting.
2. **First-run Monday script** (only when `Profile.tutorial_done == false` and on the first run):
   - Unit 1 is generated with the archetype `estate` and contains **The Little Dancer** (the music
     box), with strong signs, so the first cursed reveal is guaranteed. The stethoscope hears its
     music; "Wind me at 3:00" teaches timed rules on the first night (GDD 8.4).
   - Hints: the peek, the lot sheet, bidding, passing, "watch the other bidders", the pallet, the
     workbench, each scanning tool on first use, the chute, the incinerator, rule tags, the clipboard
     rules page, the punch clock, the wall clock and wristwatch, the breaker panel (on the first
     trip), a waking box (the first time one thumps), Marks.
   - **First-night grace**: the first rule broken in a profile's first run triggers its manifestation
     but gives a warning ("next time it will mark you") instead of a Mark.
3. **Skip**: New Run shows "Skip tutorial" when `tutorial_done` is true; a Settings option resets it.
4. **First launch**: brightness calibration and subtitle preference prompt before the main menu.
5. All hint text is placeholder keys (`[[WRITE: …]]`) for the human.
6. **Photosensitivity warning**: on every launch until the player ticks "Don't show again", a short
   screen before the main menu says the game has flickering and flashing lights and points to the
   "Reduce flashing lights" setting (button opens Accessibility). Text is a placeholder key; it shows
   for at least 3 seconds and any input continues.

## Acceptance criteria
- [ ] A new profile's first run always gets the scripted Monday.
- [ ] Every hint fires once at the right moment and never covers the peek timer or price HUD.
- [ ] Grace works exactly once per profile.
- [ ] Skip and reset work.

## Tests
- Hint trigger evaluation and show-once persistence.
- Scripted Monday generation (music box guaranteed) without breaking determinism for later days.
- Grace logic.

## Human playtest
Watch a friend or record yourself pretending to be new. Where did you hesitate? Rewrite hint text in
your own words.

## Out of scope
Voiced tutorial, video tutorials.
