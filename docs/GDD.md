# DEAD STORAGE: Game Design Document

Version 1.1, December 16, 2026 (**design freeze**). Engine: Godot 4.8. Platform: PC (Windows,
Linux, Steam Deck).
This is the source of truth for design. Specs in `docs/specs/` implement it one milestone at a time.
If a spec and this document disagree, this document wins until it is updated.
**Freeze:** the design changes only after the M09 vertical slice check or demo feedback (M16), and
every change gets a dated line in section 17.

---

## 1. One-line pitch

Bid blind on abandoned storage units at dusk, sort the haul in your backroom at night, and keep
the cursed things alive until Friday, when the Collector pays ten times what anything else is worth.

## 2. Pillars

1. **The door moment.** Every unit starts with a roll-up door screeching open and 15 seconds of
   flashlight. It is the trailer, the thumbnail and the hook. Protect it above everything.
2. **Greed versus rules.** Cursed items are the only way to make real money, and every one you keep
   adds a rule you must obey all night. Rules clash. The player chooses how much risk to hoard.
3. **Readable for viewers.** Everything a viewer needs (prices, rule tags, the clock, a rival's tell)
   is big, legible and on screen. A viewer should be able to shout advice at the streamer.
4. **Scripted dread, not chases.** No monster AI hunts the player. Fear comes from rules, timing,
   sound and things that are not where you left them.
5. **One run, one stream.** A full run fits one long stream (about 3 to 3.5 hours), a week fits one
   45 to 50 minute sitting, and the game saves at the start of every phase. The Collection catalog,
   meta upgrades and the one-week Daily Run bring players back.

## 3. Audience and comparables

Horror streamers and their viewers, fans of rule-based horror (Iron Lung, The Exit 8, Buckshot
Roulette, Mouthwashing) and of auction/flip TV. The familiar part ("storage auction") makes the game
easy to understand. The cursed rules are the new part.

## 4. The run

- A **run** lasts up to **4 weeks**, then the finale. Each week is **Monday to Friday** (5 days).
  Weekends are skipped.
- Each **day** has three phases: **Dusk** (auction), **Evening** (backroom), **Night** (00:00 to 06:00).
- **Friday night** the **Collector** knocks at **05:33** and buys cursed items (section 7.3).
- **Rent** is due at dawn on Saturday. Can't pay: run over ("Evicted").
- **Marks**: breaking a rule gives the player a Mark. **3 Marks** in one run: run over ("Taken").
- Surviving the Saturday rent check after week 4 triggers the finale (section 13).
- **Endless mode** (unlocked by finishing a run) continues past week 4 with rising rent.

### Pacing targets

| Part | Real time |
|---|---|
| Dusk auction | about 3 minutes (2 on Friday) |
| Evening in the backroom | about 3 minutes (4 to 6 boxes on an average day) |
| Night | about 3.5 minutes |
| Summary and transitions | about 30 seconds |
| **One day** | **about 9 to 10 minutes** |
| **One week** (the demo) | **about 45 to 50 minutes** |
| **Full run** (4 weeks plus finale) | **about 3 to 3.5 hours** |

If playtests run long, cut boxes and waiting first, never the door peek.

### Run seed

Every run has a seed (shown on the pause screen and end screen as a short code, e.g. `GRAVEL-7Q4M`).
The same seed gives the same units, contents, items and night events, so viewers can try the
streamer's run. A **Daily Run** is one seeded week (Monday to Friday, about 45 minutes) with a seed
made from the calendar date, scored by cash left after rent.

## 5. Dusk: the auction

Location: **Gravel Hill Self Storage**, a row of roll-up units at dusk (simpleOnes Self Storage kit).

### Flow per day

1. Player arrives at the lot. The auctioneer and rivals stand at the first unit.
2. Monday to Thursday: **3 units** go up. Friday: **2 units**.
3. For each unit:
   - The auctioneer cuts the lock; the roll-up door opens (signature sound).
   - **Peek**: 15 seconds. The player stands at the threshold and can look around with the flashlight
     but cannot step inside. Rivals peek at the same time and react.
   - **Lot sheet** (clipboard, toggle with Tab): unit number, size, days delinquent, previous tenant
     name, one line of flavour ("tenant listed as deceased").
   - **Bidding** (section 5.2).
   - Winner's padlock goes on the door. Contents arrive in the backroom that evening.
4. After the last unit, the player drives to the backroom (a short fade, no driving gameplay).

### 5.1 What the peek shows

- Box count and rough sizes, furniture silhouettes, visible items (a guitar case, a doll's arm).
- **Signs** that hint at a cursed item: scratch marks inside the door, a salt line, a crucifix nailed
  upside down, breath fog in a warm evening, a child's drawing taped to a box. Signs are hints, not
  guarantees (about 75% reliable).
- Upgrades can add seconds or a wider flashlight beam.

### 5.2 Bidding rules

- English ascending auction. Opening bid: **S $25, M $50, L $100**.
- Increments: **$10** below $200, **$25** from $200 to $499, **$50** at $500 and above.
- The player bids with the Bid action (raise paddle). You cannot outbid yourself.
- After each bid the auctioneer counts down: "going once" at 3.0 s, "going twice" at 5.5 s,
  "sold" at 8.0 s. Any new bid restarts the count.
- The player can **pass** (skip the rest of this unit) with a button.
- Money is paid immediately when a unit is won. You cannot bid more than your cash.

### 5.3 Rivals

Rivals are the main source of information. Each has a hidden valuation per unit, a budget per day
and readable habits. Valuation = true value x personal bias for that unit's contents x noise (0.85 to
1.15). Bias rises for item categories the rival likes and for cursed units if the rival is drawn to
them, and falls for categories they avoid.

| Rival | Habit | Tell (what the player can read) |
|---|---|---|
| **Marlene Voss** (antiques dealer) | Overvalues antiques and dolls | When she likes a unit she does LookAround at the others during the peek. Two quick bids in a row mean she is near her limit. |
| **Duke Pruitt** (flipper, bluffer) | Bids fast early on everything, folds once price passes about 60% of his valuation | Steps back half a step one bid before he folds. |
| **Hollis** (quiet money) | Waits, then bids only after "going twice". Never bids on S units. | Sits on his cooler (Sit clip) when he is out for the day. |
| **Sister Agnes** (post-demo) | Refuses to bid on any unit with a cursed item | Crosses herself and walks away. This tells the player the unit is cursed. |
| **Ray Okafor** (post-demo, electronics) | Overvalues electronics, avoids furniture | Points (Point clip) at the unit the moment the door opens if he sees electronics. |
| **The Thin Man** (post-demo, week 3+) | Bids only on cursed units and never blinks | No tell. He is wrong 20% of the time. |

Rules for rival AI:
- Reaction delay between 0.6 s and 2.5 s, varied per rival.
- A rival bids if `current_price + increment <= valuation x aggression` and it is within budget.
- Rivals never bid against themselves. At most one rival bids per 0.5 s window, so bids stay readable.
- Every rival has 4 to 6 voice barks (text plus subtitle until voice acting arrives).

## 6. Evening: the backroom

Location: the player's own rented unit, fitted out as a workshop (Pizza Doggy interiors).
One room, about 6 m x 8 m, with a roll-up door to the alley and a small Collector's hatch.

### 6.1 Stations

| Station | Use |
|---|---|
| **Pallet** next to the workbench (two steps away) | Won boxes appear here |
| **Workbench** | Place one box to scan it with tools, then open it |
| **Liquidator chute** | Drop normal items in for instant cash (their liquidation value) |
| **Incinerator** | Destroy anything for $0. Removes a cursed item and its rules |
| **Shelf A** (top and bottom) | Storage. Lit by the desk lamp if it is on |
| **Shelf B** (top and bottom) | Storage. Dim |
| **Steel locker** | Dark and enclosed. Holds 2 items |
| **Chest freezer** | Cold, dark, enclosed. Holds 1 item |
| **Drain** (floor) | Low. Wet |
| **Light switch** | Overhead fluorescent on or off |
| **Breaker panel** (far wall, by the alley door, about 6 m from the workbench) | Resets the power after a breaker trip (section 7.2) |
| **Catalog phone** (shop) | Buy tools, upgrades and supplies (section 9) |
| **Punch clock** | Start the night (00:00). The evening has no timer |

### 6.2 Boxes and loot

- Unit size sets box count: **S 2 to 3, M 3 to 4, L 4 to 6**. S and M boxes hold 1 to 3 items;
  L boxes hold 2 to 3. (Fewer, fuller boxes keep the evening near 3 minutes; loot per unit is in
  section 9.)
- Carry one box at a time. The pallet is two steps from the workbench, so hauling is never a chore.
- Opening a box on the workbench shows its items one by one (inspect view: rotate, read the tag).
- **Normal items** go in the chute for their liquidation value:

| Tier | Value | Share of items |
|---|---|---|
| Junk | $2 to $15 | 45% |
| Common | $15 to $60 | 35% |
| Valuable | $60 to $250 | 17% |
| Jackpot | $250 to $900 | 3% |

- **Cursed items** cannot go in the chute (it spits them back with a bang). They can be kept for the
  Collector or burned for $0.
- Unopened boxes cannot be sold. An unopened box with **no** cursed item stays quiet overnight.
- An unopened box **with** a cursed item **wakes** during the night (section 7.2): the item bursts
  out and its rules apply at once, before the player has read them. Hoarding unopened boxes is a
  gamble, not a safe hiding place. Scan, then open or burn.

### 6.3 Scanning tools

Scanning happens on the workbench before opening. Each tool shows something different:

| Tool | How to get it | What it reveals |
|---|---|---|
| **Flashlight** | Start | Nothing extra in the backroom. Used for the peek and at night |
| **Stethoscope** | Start | Sound from inside: ticking (clock or watch, valuable), rattle (coins), music (music box), breathing (a cursed item is inside) |
| **Thermal scanner** | Shop, $250 | Cold spot = cursed item inside. Warm blob = rats (a jump scare, the box is junk) |
| **UV lamp** | Shop, $350 | Hidden handwriting on the box: shows one of the cursed item's rules before opening. Also shows collector stamps on valuables |

Scanning is optional but lets the player burn a cursed box unopened (safe), open it knowing what
rules are coming, or spot a box that will wake tonight.

## 7. Night: 00:00 to 06:00

### 7.1 The clock

- The player clocks in at the punch clock. The roll-up door locks. The night lasts about
  **3.5 real minutes** (1 in-game hour = **35 seconds**). A wall clock and a wristwatch show the time.
- The player must stay in the backroom and keep every kept cursed item's rules.
- **Rule checks** happen at times or events set by each rule (section 8). Timed actions have a
  window of at least **±15 in-game minutes** (about 17 real seconds in total).
- **Breaking a rule**: that item's **Manifestation** plays (a scripted scare, 3 to 8 seconds) and the
  player gets a **Mark**. The item is **soured** for the week: its Collector price drops to 50% and
  it loses its night bonus (section 7.3).
- At 06:00 dawn breaks, the door unlocks, and a **day summary** shows cash earned, Marks and rules kept.

### 7.2 Night events and pacing

- **Pacing rule:** something happens at least every **40 real seconds** (an ambient event, a rule
  event, a breaker trip or an item waking). The night schedule fills any longer gap with an ambient
  event. No dead air.
- **Ambient events** run all night whether or not rules are broken (fluorescent flicker, distant
  knocking on the roll-up door, rain, a dog barking). They build dread and some are fake-outs.
- **Breaker trip:** at least one every night, at a seeded time between 00:45 and 04:30, never inside
  a timed-action window. The overhead light and every mains lamp (including Never-Off) go dark until
  the player crosses the room and holds interact on the breaker panel for 1 second. Candles and the
  battery lantern stay lit; the chest freezer stays cold. Rules about light (`lit`, `dark`, `state`
  rules on lamps) get **15 real seconds of grace** from the trip, so a player who goes straight to the
  panel can save them. "When the lights go out" prohibitions are live until the power is back. Leaving
  the power off is allowed and sometimes clever.
- **Waking boxes:** each unopened box that holds a cursed item wakes at a seeded time between 01:00
  and 02:30. For about 10 real seconds it thumps and shifts (a warning the player can hear), then it
  bursts open: the item lands on the floor nearby and its rule tag lands **face down** somewhere in
  the room, findable with the flashlight. The item's rules apply from that moment, with **30 real
  seconds of grace** (the same setup grace as the start of the night). A woken item never counts a
  night bonus for the night it woke.

### 7.3 The Collector (Friday)

- At **05:33** on Friday night, three knocks at the hatch. The clock **pauses** while the hatch is open.
  The player places cursed items on the hatch tray; each is paid on the spot. Delivered items' rules
  end immediately.
- **Price** = the item's base price (rolled from its range by seed) x **(1 + 0.25 per clean night)**,
  up to **4 clean nights (x2.0)**. A **clean night** is a full night (00:00 to 06:00, or to the
  Collector on Friday) that the item spent out of its box in the backroom with none of its rules
  broken. An item bought Monday and kept clean all week reaches x2.0; one opened Thursday evening
  reaches x1.5.
- **Soured** items pay 50% of base price with no night bonus.
- After the hatch closes, about 15 real seconds remain until dawn. Friday ends on the climax.

### 7.4 Manifestations (examples)

Lights cut out and something breathes next to you. The item is now somewhere else. Knocking from
inside the locker. A figure behind the roll-up door's gap. The phone rings with no line connected.
The mannequin is closer. Handprints on the inside of the freezer lid. Each cursed item has 1 to 2
manifestations. They are fixed sequences with sound, light and object changes, never a chase.

### 7.5 Supplies (consumables)

| Supply | Price | Effect |
|---|---|---|
| **Salt** | $40 | Pour a line across a zone. Blocks the next Mark gained from an item in that zone, once |
| **Candle** | $20 | Lights a zone for 2 in-game hours without electricity |
| **Drop cloth** | $10 | Covers an item (needed by some rules) |

## 8. Cursed items and rules

Every cursed item has a **rule tag**: a handwritten card tied to it, written in Caveat Bold, legible
on stream. Tags carry 1 to 3 rules. Rules are data, not code (see `data/cursed_items.json`).

### 8.1 Rule types

| Type | Meaning | Example |
|---|---|---|
| `placement` | Must be in a zone with or without a property | "Keep me in the dark." |
| `state` | Must stay in a state all night | "Keep me lit from midnight to dawn." |
| `timed_action` | Do an action at a time (with a window) | "Wind me at 3:00." (2:45 to 3:15) |
| `response` | When an event happens, react within a window | "Answer before the third ring." |
| `prohibition` | Never do something during the night | "Don't look at me when the lights go out." |
| `separation` | Must not share a zone with other cursed items | "Never let two of us share a shelf." |

Zone properties: `lit`, `dark`, `cold`, `enclosed`, `high`, `low`, `wet`, `facing_wall`.
A zone is `lit` if the overhead light is on, or a lamp or candle covers it.

### 8.2 Clashes

Rules are designed to clash so that placement is a puzzle. Example: the doll must be in the dark,
the lamp must stay on and lights Shelf A, and the overhead light must go off for the mirror. Answer:
doll in the locker, lamp on Shelf A, mirror covered on Shelf B. More items, less room.

### 8.3 Demo items (10)

| Item | Asset | Rules | Collector price |
|---|---|---|---|
| **Margaret** (porcelain doll) | Vuena doll | Keep me in the dark. / Don't look at me when the lights go out. | $700 to $900 |
| **Never-Off** (brass desk lamp) | Pizza Doggy lamp | Keep me lit from midnight to dawn. | $400 to $550 |
| **The Little Dancer** (music box) | FaultyMcNulty music box | Wind me at 3:00. / Never open my lid after I stop. | $800 to $1,000 |
| **Party Line** (rotary phone) | Vuena / FaultyMcNulty phone | Answer before the third ring. Say nothing. | $500 to $700 |
| **The Long Look** (cracked mirror) | Vuena mirror | Keep me covered. | $450 to $600 |
| **Mr. Ashby** (portrait) | Polite Paintings | Hang me facing the wall. / Don't look back. | $600 to $800 |
| **Biscuit** (teddy bear) | FaultyMcNulty bear | Keep me cold. | $350 to $500 |
| **Stand-In** (mannequin) | Vuena mannequin | After 4:00, never turn your back on me for more than 10 seconds. | $900 to $1,200 |
| **Yes/No** (spirit board) | FaultyMcNulty board | Never let two of us share a shelf. | $500 to $650 |
| **Last Breath** (gas mask) | FaultyMcNulty mask | Hang me high. / When you hear breathing, put me on. | $600 to $750 |

**Party Line and "Say nothing":** the microphone is never used. When the player answers, a voice asks
questions and a **[Speak]** prompt appears on screen, tempting them. Pressing it plays the player
character's line ("Hello? Who is this?") and breaks the rule. The player must stay on the line until
the caller hangs up (8 to 15 real seconds); hanging up early counts as speaking.

**Active items:** The Little Dancer, Party Line and Last Breath are tagged `active` (their rules make
the player do something at night). They are the pool for Monday of week 1 (section 8.4).

Launch target: **24 cursed items** (the 10 above plus 14 new), about 8 new rule variants, and item
**sets** (deliver 2 or more from the same set on one Friday for +25%). A free update about a month
after launch adds about 16 more (40 in total) with Lakeside Mini-Storage (section 15).

### 8.4 Frequency

- About **35%** of units contain one cursed item. L units can contain two.
- Monday of week 1 always contains exactly one cursed item (for teaching), drawn from the `active`
  pool so the first night has something to do. A profile's first run always uses **The Little
  Dancer** (the stethoscope hears its music, and "Wind me at 3:00" teaches timed rules).
- Every night also has at least one breaker trip (section 7.2), so even "passive" items like
  Never-Off (lamp goes dark) or Margaret (lights go out) create a moment.
- No cursed item appears twice in one run.

## 9. Economy

| Value | Number |
|---|---|
| Starting cash | $400 |
| Rent per week (1 to 4) | $350, $700, $1,200, $1,800 |
| Endless rent after week 4 | previous x 1.35 |
| Normal loot per unit, average (S / M / L) | about $300 / $425 / $750 |
| Normal loot per unit, typical range (10th to 90th percentile) | $60 to $700 / $120 to $900 / $300 to $1,350 |
| Unit true value (what rivals bid against) | normal loot + 50% of any cursed item's base price |
| Collector price | base x (1 + 0.25 per clean night), max x2.0 (section 7.3) |
| Collector price soured (rule broken that week) | 50% of base, no night bonus |
| Shop: Thermal scanner / UV lamp | $250 / $350 |
| Shop: Battery lantern (lights one zone all night, survives breaker trips) | $200 |
| Shop: Wide-beam flashlight (+40% cone) | $150 |
| Shop: Supplies | see section 7.5 |

The loot averages above come from the box counts in 6.2 and the item tiers (average item about $60).
All numbers are starting values in `data/economy.json`; M16 tunes them.

How money works: rivals bid against true value, so a clean unit returns roughly what you paid, with
luck either way. Profit comes from reading rivals and from cursed items. Liquidation pays instantly,
so cash spent at dusk mostly comes back the same evening.

Balance targets:
- **No week-1 soft-lock** (checked from M09 with a headless test): in 2,000 simulated week 1s, a bot
  that buys only clean units at up to 80% of a noisy estimate of their value pays week 1 rent in at
  least 95% of runs, and starts a dusk with less than $25 in fewer than 2%.
- A cautious player who keeps no cursed items cannot pay week 3 rent.
- A player who keeps 1 to 2 cursed items per week and keeps their rules reaches the finale in 40 to
  60% of runs.
- Greedy players (4+ items) earn the most and die the most.
The M16 simulator checks the last three.

## 10. Meta progression

- **Receipts** are earned at the end of every run: 1 per $100 paid by the Collector, plus 3 per
  week survived.
- **The Ledger** (main menu) spends Receipts on permanent unlocks:

| Unlock | Cost |
|---|---|
| Start with the Thermal scanner | 15 |
| Start with the UV lamp | 20 |
| +3 seconds of peek (2 levels) | 10, 20 |
| +$150 starting cash (3 levels) | 8, 16, 24 |
| Start with 2 Salt | 6 |
| Battery lantern from day 1 | 12 |

- New cursed items, rivals and facilities unlock by progress (weeks reached, items delivered), not by
  Receipts, so that players see new things without grinding.
- **Collection**: every cursed item discovered gets a catalog entry (model, rules, lore note, times
  delivered). Shows % complete. Streamers chase 100%.

## 11. Streamer-friendly features (no chat integration)

- Rule tags and prices readable at 1080p on a 720p stream: minimum text height 28 px at 1080p.
- Seed code on the pause screen and end screen. Daily Run: one shared seeded week, about 45 minutes,
  so a streamer can do "today's Daily" as one segment.
- End-of-run **summary card** (one screen, screenshot-ready): weeks survived, cash, items delivered,
  cause of death, seed.
- Subtitles for every voice line and important sound (phone voice, whispers, auctioneer).
- All music and sound licensed for streaming. A **Streamer Mode** setting hides the seed (to avoid
  spoilers) and mutes nothing (no licensed music to mute).
- HUD keeps the top-right and bottom-right corners clear by default (facecam space). HUD layout
  option: compact or classic.

## 12. Presentation

### Art
- PS1 look: low internal resolution (default 640 x 360, scaled with nearest filter), vertex snapping,
  affine texture warp, dithering, 15-bit colour. Shaders: our own (spec M00b). Intensity adjustable in settings
  (accessibility).
- Textures 64 to 128 px, nearest filter, no mipmaps.
- Dusk: orange and violet sky, long shadows, sodium lamp at the lot gate.
- Night: green fluorescent tube light, deep shadows, rain on the roof.
- Rule tags, lot sheets and receipts are diegetic paper objects in Special Elite and Caveat.

### Audio
- Signature sound: the roll-up door screech (the screechiest ZapSplat roller-door take).
- Auctioneer chant (voice actor; placeholder text-to-subtitle until then).
- Night bed: fluorescent hum, rain, distant traffic, building settling.
- Every cursed item has a sound identity (music box melody, phone ring, breathing).
- Buses: Master, Music, SFX, Ambience, Voice, UI.

### Camera and controls
- First person. Mouse and keyboard, and full controller support (Steam Deck).
- Default keys: WASD move, mouse look, E interact, F flashlight, LMB use tool, RMB secondary,
  G drop, Tab lot sheet / clipboard, Space bid (at auction), Shift sprint (backroom only),
  Ctrl crouch, Esc pause.

## 13. Story and finale (full game)

Light story told through lot sheets, tenant names and the Collector's lines. Every unit's previous
tenant was a former employee of the Collector.

**The finale.** On Friday of week 4, the last unit's lot sheet has the player's own name, and no one
else bids. It is delivered after the week 4 rent is paid. That evening the player opens it and finds
the items coming back for them:
- the **3 highest-paid items** they sold to the Collector this run, and
- up to **3 items whose rules they broke** this run (most recent first),
each with all its rules, for **3 to 6 items** in total. If there are fewer than 3 (a clean player who
delivered little), unseen cursed items fill the gap. A clean player still faces a full room.
The finale night follows the normal night rules with every finale item live. Surviving to dawn ends
the run with the "Paid in Full" ending. Endless mode unlocks.

## 14. Demo scope

This section is the full demo (v0.2). The first public demo, v0.1, is smaller so it can ship in
February: see 14.1.

- Week 1 only (Monday to Friday), Collector on Friday, rent check Saturday dawn, then a thank-you
  screen with the Steam wishlist link.
- Rivals: Marlene, Duke, Hollis.
- Cursed items: the 10 in section 8.3 (a run sees 3 to 5 of them).
- Tools: flashlight and stethoscope at start; thermal scanner and UV lamp in the shop.
- Length: about 45 to 50 minutes (section 4 pacing). Settings, pause, subtitles, controller
  support, Steam Deck friendly.

### 14.1 Demo v0.1 (target: first week of February 2027)
- Free on itch.io first, and as a free Steam demo when Steamworks onboarding and Valve's reviews allow.
- Same week 1 as above, with 6 cursed items: The Little Dancer, Party Line, Last Breath, Margaret,
  Stand-In and Never-Off. The other 4 come in v0.2.
- Tools: flashlight, stethoscope and thermal scanner from the start. No shop or UV lamp; instead an
  evening kit tops up to 2 candles, 1 salt and 1 drop cloth on the backroom shelf each evening.
- No run saving (one sitting of about 45 minutes); settings and profile save. No achievements, rich
  presence or cloud saves.
- What happens after it (a fast, smaller 1.0, or Next Fest in June) is decided two weeks after release:
  docs/specs/README.md, "After the demo".

## 15. Full game scope (launch)

- 4-week run with finale, Endless mode, Daily Run (one week).
- **24 cursed items**, 6 rivals, **2 facilities**: Gravel Hill (weeks 1 to 2) and Route 9 Climate
  Control (weeks 3 to 4, indoor hallways).
- Ledger meta progression, Collection catalog, Steam achievements (25), cloud saves.
- Languages at launch: English plus Spanish, Brazilian Portuguese, German, French, Russian,
  Simplified Chinese and **Japanese** (horror streamer markets). Korean is decided after the demo,
  from the regional wishlist data in Steamworks.

**If the demo is a hit** (decided two weeks after its release), 1.0 ships early and smaller: 16 cursed items,
5 rivals (no Thin Man yet), Gravel Hill for all 4 weeks, no Endless or Daily Run yet, and the
languages whose translations are ready. Route 9, the rest of the items and modes arrive in free
updates (docs/specs/README.md, "After the demo").

**Free update, about a month after launch:** Lakeside Mini-Storage (flooded, cold) and about 16 more
cursed items (40 in total). It gives every streamer who covered the game a reason to come back, and
gives you a reason to email them again.

## 16. Out of scope (do not build)

Multiplayer, chat integration, chase monsters, open-world driving, crafting, a shopfront or
customer sim, procedural story generation, generative AI content in the shipped game, microphone
input of any kind.

## 17. Change log

- **1.1 (December 16, 2026), design freeze.** Unopened cursed boxes wake at night (7.2); Collector
  pays a clean-night bonus and comes at 05:33 (7.3); nights 3.5 minutes with a 40-second pacing rule
  and a nightly breaker trip (7.1, 7.2); half the boxes and loot numbers fixed to match (6.2, 9);
  pallet next to the workbench; Hand Truck replaced by the battery lantern; 4-week run, rent table
  and pacing targets (4, 9); Daily Run is one week; Monday's item comes from the `active` pool and
  the first run uses The Little Dancer (8.4); Party Line's [Speak] temptation (8.3); finale brings
  back sold and broken items (13); launch scope 24 items and 2 facilities, Lakeside as a free update,
  Japanese added (15). Same day, technical only: PS1 shaders are written for the project (M00b)
  instead of using GodotPSX; sounds come from the audio packs and ZapSplat instead of field
  recordings (12). Same day, schedule: a smaller first demo, v0.1, targets the first week of
  February 2027, itch.io first (14.1).
- **1.0 (December 16, 2026).** First version.
