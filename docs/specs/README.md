# Spec index

Run these in order, except before the February demo: then follow "February demo (v0.1) track" below.
Specs with more than 1 part run as several Codex tasks (see "Split specs" below).
These specs match GDD v1.1 (design freeze).
Effort names: Light = `low`, Medium = `medium`, High = `high`, Extra High = `xhigh`.

| # | Spec | Model · effort | Parts |
|---|---|---|---|
| M00 | [Project setup and foundation](M00_project_setup.md) | GPT-6.2 Sol · Medium | 1 |
| M00b | [Our own PSX shaders](M00b_psx_shaders.md) | GPT-6.2 Sol · High | 1 |
| M01 | [Main menu, pause menu and settings](M01_menus_and_settings.md) | GPT-6.2 Sol · Medium | 1 |
| M02 | [Player, interaction, carrying, subtitles](M02_player_and_interaction.md) | GPT-6.2 Sol · High | 1 |
| M03 | [Facility, unit generation, door peek](M03_facility_and_peek.md) | GPT-6.2 Sol · Medium | 2 |
| M04 | [Auction and rivals](M04_auction_and_rivals.md) | GPT-6.2 Sol · High | 2 |
| M05 | [Backroom, hauling, selling](M05_backroom_and_selling.md) | GPT-6.2 Sol · Medium | 2 |
| M06 | [Scanning tools](M06_scanning_tools.md) | GPT-6.2 Sol · High | 1 |
| M07 | [Cursed items and the rules engine](M07_cursed_items_and_rules.md) | GPT-6.3 Astra · Medium (or Sol · Extra High) | 3 |
| M08 | [The night shift](M08_night_shift.md) | GPT-6.3 Astra · Medium (or Sol · Extra High) | 4 |
| M09 | [Week loop, Collector, rent, saving](M09_week_loop_collector_saving.md) | GPT-6.2 Sol · High | 3 |
| | **Vertical slice check** (one full week playable) | | |
| M10 | [Content pass 1 (demo)](M10_content_pass_demo.md) | GPT-6 Luna · High (data), Sol · Medium (code) | 2 |
| M11 | [Shop, upgrades, meta](M11_shop_and_meta.md) | GPT-6.2 Sol · Medium | 1 |
| M12 | [Look and sound pass](M12_look_and_sound.md) | GPT-6.2 Sol · Medium | 3 |
| M13 | [Tutorial and onboarding](M13_tutorial_onboarding.md) | GPT-6.2 Sol · Medium | 1 |
| M14 | [Steam and builds](M14_steam_and_builds.md) | GPT-6.2 Sol · High | 2 |
| M15 | [Demo build](M15_demo_build.md) | GPT-6.2 Sol · High | 3 |
| | **Demo ships** | | |
| M16 | [Feedback, balance, simulator](M16_feedback_and_balance.md) | GPT-6.2 Sol · High | 3 |
| M17 | [Content pass 2 (full game)](M17_content_pass_full.md) | Luna · High (data), Sol · High (code) | 7 |
| M18 | [Full run, finale, modes](M18_full_run_finale_modes.md) | GPT-6.2 Sol · High | 4 |
| M19 | [Collection, achievements, streamer features](M19_collection_achievements_streamer.md) | GPT-6.2 Sol · Medium | 3 |
| M20 | [Localisation, controller, Steam Deck](M20_localization_controller_deck.md) | Luna · High (strings), Sol · Medium (UI) | 4 |
| M21 | [Launch preparation](M21_launch_prep.md) | GPT-6.2 Sol · High | 5 |
| M22 | [Post-launch support](M22_post_launch.md) | Sol · Medium, Luna · High | 2+ |


## February demo (v0.1) track

**Goal:** a free demo on itch.io in the first week of February 2027 (your target), and on Steam
when your Steamworks onboarding and Valve's reviews allow. To get there, demo v0.1 is a smaller
version of the GDD's demo (GDD 14.1). Everything left out comes back in v0.2, which goes into the
full game either way.

Run these tasks in this order instead of the index order. There are no time estimates on purpose:
nobody knows how long each one will take. Work through the list and watch the milestones below.

| # | Task | In v0.1 | Left for v0.2 |
|---|---|---|---|
| 1 | Setup and M00 | all | |
| 2 | M00b | all | |
| 3 | M01 | all (the credits screen is needed for the CC BY credits) | |
| 4 | M02 | all | |
| 5 | M03 a | all | |
| 6 | M03 b | all, including the screenshot mode (item 7) | |
| 7 | M04 a | all | |
| 8 | M04 b | all. **Milestone 1** | |
| 9 | M05 a, b | all | |
| 10 | M06 | items 1 to 4, 6, 8; the stethoscope **and the thermal scanner from the start** | UV lamp (item 5); tools from the shop |
| 11 | M07 a, b, c | the **6 v0.1 items** below | the other 4 demo items |
| 12 | M08 a | all | |
| 13 | M14 a | items 1, 2, 6 to 10 (Steam basics, store link, Deck defaults, Steam and itch.io builds, logs). **Milestone 2** | items 3 to 5 (achievements, rich presence, cloud saves) |
| 14 | M08 b, c, d | all; supplies come from a free evening kit (M08 item 7) | supplies from the shop |
| 15 | M09 a, c | phase machine, Collector, rent, run end, demo flag, Profile, week-1 economy check | **run saving** (part b): the demo is one 45-minute sitting. Settings and Profile still save |
| 16 | M10 a, b | the 6 items complete, **40+** normal items, all 6 archetypes, barks; validation and texture look | the other 4 items; 60+ normal items |
| 17 | M12 a, b, c | all. **Milestone 3** | |
| 18 | M13 | items 1, 2, 3, 5, 6 (hints, first-run Monday, skip, photosensitivity warning) | item 4 (brightness calibration on first launch) |
| 19 | M15 | all, for both itch.io and Steam | |

**Not in v0.1 at all:** M11 (shop, upgrades, receipts, ledger, collection screen).

**The 6 v0.1 cursed items** (GDD 8.3): The Little Dancer (music box, the first-run item), Party Line
(phone), Last Breath (gas mask), Margaret (doll), Stand-In (mannequin) and Never-Off (lamp). That
covers a timed action, the [Speak] temptation, breathing, darkness and gaze, the mannequin and a light
rule that the breaker trip breaks. Mr. Ashby, The Long Look, Biscuit and Yes/No come in v0.2.

**Milestones.** Each one unlocks something outside the code. Do it when you reach the milestone,
not on a date.
1. **The door peek and the auction work with the PS1 look.** Take 5+ screenshots with the screenshot
   mode. If Steamworks lets you, submit the base game's store page for review (it needs the capsule
   art), and publish the Coming Soon page the day it's approved.
2. **A demo build runs through Steam** (after M14 a). Once your onboarding is done and the store page
   is approved: upload it to the demo app, play it for 5+ minutes through the Steam client (Valve
   requires that), and submit the demo build for review, even though the night isn't finished. A
   build that has passed review can be replaced later without another review, so the final build
   goes up on release day.
3. **Everything in v0.1 is in.** **Text freeze:** every `[[WRITE]]` line is written by you (rule
   tags, barks, Collector lines, hints, end screen). Now pick the release day and tell creators.

**If the first week of February starts to look unrealistic,** cut in this order before you move the
date:
1. The thermal scanner (stethoscope only).
2. Never-Off (5 items).
3. Hints, down to the ones the first-run Monday needs.
4. Hollis (2 rivals).

If it still doesn't fit, move the date. Don't ship a broken demo to streamers; late is better.

Never cut: the door peek, the auction, the music box first, the breaker trip, the Collector, settings
and subtitles, the end screen, 60 fps on Steam Deck settings.

**Steam may come later than itch.io.** Steam steps wait for your onboarding (tax and identity) and
then for Valve's reviews. Release on itch.io anyway. Until the game has a Steam page, the end
screen's Wishlist button becomes "Follow" and opens the itch.io page (M15 item 2); add the Steam
link to `data/links.json` and to the itch.io page the day the Coming Soon page goes up.

**v0.2** (everything in the "Left for v0.2" column, M11, and anything the demo's players find) is
the first work after release. It goes into the demo only if the demo needs an update anyway.

## After the demo: decide two weeks after release

Look at three things:
- **Videos you didn't ask for**: someone with 100k+ subscribers, or 10+ creators you never contacted.
- **Interest still growing in week 2**, not just the release spike: itch.io downloads and follows,
  Discord joins, and Steam wishlists once the page is up.
- **People finishing it**: Steam demo median playtime of 30+ minutes (the demo is about 45) if the
  Steam demo is out; otherwise, how many videos and comments reach the Friday Collector.

These are my rules of thumb, not industry numbers. Two of three means it's a hit.

**Hit: fast 1.0.** Every week counts against clones, so ship a smaller 1.0 and add the rest in free
updates:

| Task | For 1.0 | Moved to free updates |
|---|---|---|
| v0.2 | all | |
| M16 a | simulator and balance targets | local stats |
| M17 | 6 new cursed items (16 total), 4 new rule types, Sister Agnes and Ray | 8 more items, 4 more rule types, item sets, The Thin Man |
| M18 | escalation by week, unlock rules, the finale | Route 9 (with Lakeside), Endless, Daily Run |
| M19 | collection screen, achievements, run summary card, Streamer Mode | HUD layouts, photo mode |
| M20 | string audit, pseudo-locale, fonts, Steam Deck checklist; languages whose translations are back | the remaining languages |
| M21 | all except the asset cleanup (do it after launch) | |

Release when it's done and Steam allows: the Coming Soon page must have been up for 2 weeks, and the
full-game build must pass review, so submit it well before the day you pick (at least 3 weeks while
Valve's queue is slow).

**Not a hit yet: improve and use Next Fest.** Ship v0.2 as a demo update, fix what players struggled
with, register for Steam Next Fest (June 14 to 21, 2027) **by April 25**, and launch after it with the
full scope in the index. A game only gets one Next Fest, so don't use it on a demo you haven't fixed.

## Split specs

A spec with more than one part runs as one Codex task per part, in order, all on the spec's branch.
At the end of each part, playtest what it built (or check the tests passed, for logic-only parts),
send fixes if needed, then start the next part in a **new** Codex task. Only the last part ends with
"Ready to merge". Item numbers refer to the spec's "Build this" list. Parts use the spec's model and
effort unless the table says otherwise; for M17 that's GPT-6.2 Sol · High except part f, and for
M22's Lakeside tasks it's Sol · Medium for the facility and Luna · High for the items.

Run in one task: **M00, M00b, M01, M02, M06, M11, M13.** If one of these stalls or runs out of
context, split it at its "Build this" list roughly in half and start the second half in a new task.

| Spec | Part | Items | What it covers |
|---|---|---|---|
| M03 | a | 1, 2 | Lot scene and unit generator, with data and generator tests |
| M03 | b | 3 to 7 | Unit dressing, door sequence and peek, lot sheet, debug, screenshot mode |
| M04 | a | 1, 2 | AuctionModel and RivalBrain (logic only), data and all tests |
| M04 | b | 3, 4, 5 | Auction scene, day flow, barks |
| M05 | a | 1 to 5, 11 | Backroom scene, ZoneMap, arrival, opening boxes, inspect view, HUD |
| M05 | b | 6 to 10 | Chute, incinerator, storage, light switch, punch clock |
| M07 | a | 1, 2 | Cursed item data format and RuleEngine with all its tests (no scenes) |
| M07 | b | 3, 4 | Item interactions and rule tags |
| M07 | c | 5, 6, 7 | Clipboard rules page, chute and incinerator behaviour, collection hook, debug |
| M08 | a | 1, 9, 10 | NightSchedule and NightDirector (breaker trips, box wake-ups, 40-second pacing rule), clock, wristwatch, debug |
| M08 | b | 2 | EventPlayer and every event, including the breaker trip and box wake-up |
| M08 | c | 3, 4, 5 | Gaze and action tracking, mannequin, manifestations |
| M08 | d | 6, 7, 8 | Marks, supplies, dawn summary |
| M09 | a | 1 to 4, 6, 7, 9 | Phase machine, Collector, rent, run end, demo flag, Profile, debug |
| M09 | b | 5 | SaveManager |
| M09 | c | 8 | Week-1 economy check. If it fails, Codex reports the numbers and you decide the data changes. Then the vertical slice check |
| M10 | a | 1 to 4 | Normal items, archetypes, cursed item fields, rival barks (data only). **GPT-6 Luna · High** |
| M10 | b | 5, 6 | Data validation and texture look. **GPT-6.2 Sol · Medium** |
| M12 | a | 1, 2, 3 | Lighting presets, fluorescent tube, PS1 look tuning |
| M12 | b | 4 | Audio pass |
| M12 | c | 5, 6, 7 | Juice, trailer tools, performance pass |
| M14 | a | 1, 2, 6 to 10 | GodotSteam, SteamService, store link, Steam Deck defaults, Steam and itch.io builds, logs (have Steam running to playtest) |
| M14 | b | 3, 4, 5 | Achievements, rich presence, cloud saves |
| M15 | a | 1 to 4 | Scope lock, demo end screen, feedback button, first 60 seconds |
| M15 | b | 5, 6 | Bug bash and defaults review. Do your controller and Deck playthroughs (item 7) before this part, so their bugs are in the list |
| M15 | c | 8, 9, 10 | String freeze, demo build size, demo release checklist |
| M16 | a | 1, 2 | Economy simulator and balance targets |
| M16 | b | 3 | Feedback fixes: one small task per fix, each on its own `fix/m16-...` branch |
| M16 | c | 4 | Optional local stats (skip it if you don't need it) |
| M17 | a | 2 | First 4 new rule types: RuleEngine support, tests, clipboard display |
| M17 | b | 2 | The other 4 rule types |
| M17 | c | 1, 6 | Cursed items 11 to 17: data, interactions, one manifestation each. Write `docs/content/cursed_items_full.md` before this part |
| M17 | d | 1, 6 | Cursed items 18 to 24, plus the 6 new generic manifestations |
| M17 | e | 3, 4 | Item sets and the three new rivals |
| M17 | f | 5 | 150+ normal items, new archetypes, show items and signs (data only). **GPT-6 Luna · High** |
| M17 | g | 7 | Data validation and distribution tests, then a simulator run. **GPT-6.2 Sol · High** |
| M18 | a | 1, 6 | Escalation by week and unlock rules |
| M18 | b | 2 | Route 9 facility, built as data so Lakeside needs little code later |
| M18 | c | 3 | Finale |
| M18 | d | 4, 5 | Endless mode and Daily Run |
| M19 | a | 1, 2 | Collection screen and achievements |
| M19 | b | 3, 4 | Run summary card and Streamer Mode |
| M19 | c | 5, 6 | HUD layouts and photo mode |
| M20 | a | 1, 4 | String audit and pseudo-locale overflow fixes. **Sol · Medium** |
| M20 | b | 2 | Language columns from your translators' files, language picker, OS language. **Luna · High** |
| M20 | c | 3, 5 | Fonts and diegetic text auto-fit. **Sol · Medium** |
| M20 | d | 6, 7 | Controller glyphs, rebinding, aim assist, Steam Deck checklist. **Sol · Medium** |
| M21 | a | 1, 2 | Release branch, RC builds, save migration |
| M21 | b | 3, 4, 5 | Final balance, performance, 2-hour soak test |
| M21 | c | 6, 7, 8 | Final credits screen, achievements and cloud retest, trailer capture polish |
| M21 | d | 9 | Asset cleanup, on its own branch `m21-asset-cleanup` |
| M21 | e | 10 | Launch checklist |
| M22 | a | 1, 2, 3 | Hotfix workflow, bug intake, save safety |
| M22 | b+ | 4 | Lakeside update in three tasks: the facility, then items 25 to 32, then items 33 to 40 with their manifestations |

Prompt for a part (DIRECTIONS.md 3.2 has the full template):
```
Implement part b of M08 (docs/specs/README.md, "Split specs"). Codex checks docs/STATUS.md that part a is done.
```
