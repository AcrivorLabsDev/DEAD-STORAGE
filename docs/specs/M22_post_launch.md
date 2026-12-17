# M22: Post-launch support

**Codex:** GPT-6.2 Sol, Medium (fixes); GPT-6 Luna, High (data-only updates) · **Depends on:** launch

## Goal
Fix fast, communicate clearly, and give players reasons to come back.

## Build this
1. **Hotfix workflow**: `hotfix/x.y.z` branches from the release tag; one fix per commit; regression
   test for each logic bug; version bump; build script; changelog entry that doubles as a Steam news
   post (`docs/patch_notes/x.y.z.md` template written in plain player language).
2. **Bug intake**: `docs/playtest/bugs_live.md` format (version, seed, steps, log file); the human
   copies reports in from Steam forums and Discord; the agent triages into blocker / major / minor.
3. **Save safety**: every patch keeps old saves loading (migration tests for each released version).
4. **First content update, free** (GDD 15; about a month after launch): **Lakeside Mini-Storage**
   (flooded lot, puddles and wet floors make the `wet` property common, colder, fog makes lit rules
   harder) and **about 16 more cursed items** (40 in total), plus their manifestations. Data-first:
   the facility and items should need little or no new code if M18 built facilities as data. The
   human announces it to every streamer who covered the game. Later updates get their own spec files
   written by the human, using these specs as a template.

## Acceptance criteria
- [ ] A hotfix can go from bug report to Steam build in under 24 hours.
- [ ] No release breaks existing saves.
