# M19: Collection, achievements and streamer features

**Codex:** GPT-6.2 Sol, Medium · **Depends on:** M18

## Goal
Give long-term goals and make the game easy to stream and share.

## Build this
1. **Collection screen**: grid of all cursed items (24 at launch, 40 after the update; built from data) (undiscovered shown as silhouettes), detail view
   with a rotating 3D model in a small viewport, the tag, lore note (human text), times delivered,
   times broken, first found date. Completion %. Sets section.
2. **Achievements**: the full set of 25 in `data/achievements.json` (human approves the list), wired to
   events, including set completions, each facility, the ending, Endless milestones, Daily streaks.
3. **Run summary card**: one clean screen at run end (screenshot-ready at 1920 x 1080 and 1280 x 720):
   seed, weeks survived, cash, items delivered with icons, Marks, cause of death, facility, date.
   "Copy seed" button.
4. **Streamer Mode** (setting): hides the seed and any personal data (player's chosen name in the
   finale replaced with "You"); keeps the top-right and bottom-right corners clear.
5. **HUD layouts**: compact and classic from Settings; a "HUD scale" slider (80% to 140%).
6. **Photo mode** (pause menu, evenings and nights only): free camera within 3 m of the player, hide
   HUD, field of view, PS1 effect toggle, a "frame" overlay with the game logo (optional). Great for
   thumbnails.

## Acceptance criteria
- [ ] Collection is accurate and persists; all 25 achievements fire in a test profile.
- [ ] The summary card fits on screen at 1280 x 720 without overlap.
- [ ] Streamer Mode hides seed and name everywhere.
- [ ] Photo mode can't be used to escape the room or skip rules (time is frozen).

## Tests
- Achievement conditions from recorded event streams.
- Collection stats aggregation.
