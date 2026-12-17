# M04: The auction and rival bidders

**Codex:** GPT-6.2 Sol, High · **Depends on:** M03

## Goal
A readable, tense live auction against three rivals whose habits the player can learn.

## Player-facing result
After each peek, the auctioneer opens bidding. Rivals raise their paddles, bark, and show tells. You
bid with Space (or A), pass with a button, win or lose, and move on to the next unit. After the last
unit the day moves to the evening.

## Build this
1. **AuctionModel** (`src/core/auction_model.gd`, pure logic):
   - States: `OPEN, GOING_ONCE, GOING_TWICE, SOLD, PASSED`. Opening bids and increments from
     `data/auction.json` (GDD 5.2). Countdown 3.0 / 5.5 / 8.0 s; any valid bid resets it.
   - `place_bid(bidder_id) -> bool` rejects: bidder already high bidder; player cash < next price;
     rival budget < next price. `tick(delta)` advances the countdown. Emits results as return values or
     a signal-free event list (pure logic).
   - The player may pass; passing ends the player's part (rivals continue to a result).
2. **RivalBrain** (`src/core/rival_brain.gd`): per rival per unit:
   - `valuation = true_value x bias(contents) x noise(0.85..1.15)`; bias from `data/rivals.json`
     (category multipliers, cursed multiplier).
   - Bids when `price + increment <= valuation x aggression` and within the day's budget.
   - Reaction delay sampled per rival (0.6 to 2.5 s ranges in data). At most one rival bid per 0.5 s.
   - Habits (data-driven flags): Marlene (antiques/doll bias 1.6, "two quick bids when near limit"),
     Duke (bids fast early, folds when price passes 60% of valuation; `step_back` tell one bid before
     folding), Hollis (bids only in `GOING_TWICE`, never on S units, `sit` tell when out of budget).
   - Emits **tell events** (`look_around`, `step_back`, `sit`, `point`) that the scene turns into
     animations. Tells are reliable (90%) so players can learn them.
   - Deterministic through `Rng.stream("auction")`.
3. **Auction scene** (part of the facility scene):
   - Auctioneer NPC (`auctioneer.glb`) at the door with a clipboard; rivals (`marlene.glb`,
     `duke.glb`, `hollis.glb`) in a loose arc. All from `assets/characters/rivals/elbolilloduro/`.
     They use Mixamo bone names with an arms-down rest pose: retarget the Quaternius Universal
     Animation Library 2 clips with Godot's humanoid bone map (`SkeletonProfileHumanoid`).
     Animations: Idle, LookAround, Point, Sit; step-back as a short tween. Bid = Point + bark
     subtitle.
   - Auctioneer chant via subtitles (text keys; voice later). "Going once", "going twice", "Sold to …".
   - **HUD** (top-left, keeps right corners clear): current price, high bidder name, next bid amount,
     your cash, countdown word. Large, high contrast.
   - Player input: `bid` places a bid at the next increment; `pass_unit` passes (hold 0.5 s to avoid
     accidents).
   - Win: padlock with your tag is placed on the door; cash deducted; `RunState.won_units` updated;
     `Events.unit_won`. Loss: winner's bark.
4. **Day flow** (`src/auction/auction_day.gd`): unit 1 → peek → bid → unit 2 … → after the last unit,
   fade and go to the evening (stub scene until M05). Walk between units or fade (fade if > 15 m).
5. **Barks**: 4 to 6 per rival as text keys with `[[WRITE: …]]` placeholders (the human writes them).
6. Debug: set cash, show rival valuations, force a rival to win, skip to sold.

## Data
`rivals.json` (id, name key, model path, biases, aggression, budget per day, reaction delay range,
habit flags, tell probabilities, bark keys), `auction.json` additions.

## Acceptance criteria
- [ ] A full day of 3 auctions plays start to finish with no stuck states.
- [ ] You can't bid more than your cash or outbid yourself; passing works.
- [ ] Rivals never bid above valuation x aggression or their budget.
- [ ] Duke shows the step-back tell before folding in at least 90% of folds.
- [ ] Hollis bids only during "going twice" and never on S units.
- [ ] Bids are readable: never two rival bids within 0.5 s.
- [ ] HUD numbers are readable at 1280 x 800 and on a 720p stream capture.

## Tests
- Increments at each price band; countdown reset; state transitions.
- 1,000 simulated auctions per rival profile: limits respected, deterministic for a seed, always ends.
- Duke folding point between 55% and 65% of valuation on average.

## Human playtest
Play 5 days of auctions. Can you learn each rival's habit within 2 days? Did you ever feel cheated?
Is the countdown too fast or too slow? Note prices that felt wrong.

## Out of scope
Voice acting, Sister Agnes / Ray / The Thin Man (M17), the backroom.
