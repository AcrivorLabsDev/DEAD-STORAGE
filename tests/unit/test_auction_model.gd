extends TestCase
## Verifies pricing, countdowns, pass behavior and settlement independently of presentation.


func test_openings_and_increment_bands_use_the_current_price() -> void:
	var rules: Dictionary = Data.table("auction")
	var sizes: Array[StringName] = [&"S", &"M", &"L"]
	var openings: Array[int] = [25, 50, 100]
	for index: int in sizes.size():
		var auction: AuctionModel = AuctionModel.new(rules, sizes[index], 1000)
		assert_eq(auction.price, 0)
		assert_eq(auction.next_price(), openings[index])
		assert_true(auction.place_bid(AuctionModel.PLAYER_ID))
		assert_eq(auction.price, openings[index])
		assert_eq(auction.next_price(), openings[index] + 10)
	var prices: Array[int] = [199, 200, 499, 500]
	var next_prices: Array[int] = [209, 225, 524, 550]
	for index: int in prices.size():
		rules["opening_bid"]["small"] = prices[index]
		var auction: AuctionModel = AuctionModel.new(rules, &"S", 1000)
		assert_true(auction.place_bid(AuctionModel.PLAYER_ID))
		assert_eq(auction.next_price(), next_prices[index])


func test_countdown_transitions_and_no_bid_result() -> void:
	var auction: AuctionModel = AuctionModel.new(Data.table("auction"), &"S", 100)
	auction.tick(2.9)
	assert_eq(auction.state, AuctionModel.State.OPEN)
	auction.tick(0.1)
	assert_eq(auction.state, AuctionModel.State.GOING_ONCE)
	auction.tick(2.5)
	assert_eq(auction.state, AuctionModel.State.GOING_TWICE)
	auction.tick(2.5)
	assert_eq(auction.state, AuctionModel.State.PASSED)
	assert_eq(auction.high_bidder, &"")
	assert_eq(auction.price, 0)
	assert_eq(auction.remaining_funds(AuctionModel.PLAYER_ID), 100)
	var events: Array[Dictionary] = auction.drain_events()
	assert_eq(events.map(func(event: Dictionary) -> float: return event["at"]), [3.0, 5.5, 8.0])
	assert_true(auction.drain_events().is_empty())
	assert_false(auction.place_bid(AuctionModel.PLAYER_ID))


func test_countdown_resets_only_for_valid_bids_and_settles_once() -> void:
	var auction: AuctionModel = AuctionModel.new(Data.table("auction"), &"M", 50)
	auction.tick(6.0)
	assert_false(auction.place_bid(&"unknown"))
	assert_eq(auction.state, AuctionModel.State.GOING_TWICE)
	assert_true(auction.place_bid(AuctionModel.PLAYER_ID))
	assert_eq(auction.state, AuctionModel.State.OPEN)
	assert_eq(auction.remaining_funds(AuctionModel.PLAYER_ID), 50)
	auction.tick(3.0)
	assert_false(auction.place_bid(AuctionModel.PLAYER_ID))
	assert_eq(auction.state, AuctionModel.State.GOING_ONCE)
	auction.tick(12.0)
	assert_eq(auction.state, AuctionModel.State.SOLD)
	assert_almost_eq(auction.elapsed, 14.0)
	assert_eq(auction.high_bidder, AuctionModel.PLAYER_ID)
	assert_eq(auction.remaining_funds(AuctionModel.PLAYER_ID), 0)
	auction.drain_events()
	auction.tick(5.0)
	assert_true(auction.drain_events().is_empty())
	assert_eq(auction.remaining_funds(AuctionModel.PLAYER_ID), 0)


func test_player_cannot_exceed_cash_or_raise_own_bid() -> void:
	var rules: Dictionary = Data.table("auction")
	var short: AuctionModel = AuctionModel.new(rules, &"L", 99)
	assert_false(short.place_bid(AuctionModel.PLAYER_ID))
	assert_eq(short.price, 0)
	var funded: AuctionModel = AuctionModel.new(rules, &"L", 1000)
	assert_true(funded.place_bid(AuctionModel.PLAYER_ID))
	assert_false(funded.place_bid(AuctionModel.PLAYER_ID))
	assert_eq(funded.price, 100)


func test_player_can_pass_with_or_without_a_binding_bid() -> void:
	var rules: Dictionary = Data.table("auction")
	var auction: AuctionModel = AuctionModel.new(rules, &"S", 25)
	assert_true(auction.pass_player())
	assert_true(auction.player_passed)
	assert_false(auction.pass_player())
	assert_false(auction.place_bid(AuctionModel.PLAYER_ID))
	auction.tick(8.0)
	assert_eq(auction.state, AuctionModel.State.PASSED)

	var leading: AuctionModel = AuctionModel.new(rules, &"S", 25)
	assert_true(leading.place_bid(AuctionModel.PLAYER_ID))
	assert_true(leading.pass_player())
	leading.tick(8.0)
	assert_eq(leading.state, AuctionModel.State.SOLD)
	assert_eq(leading.high_bidder, AuctionModel.PLAYER_ID)
	assert_eq(leading.remaining_funds(AuctionModel.PLAYER_ID), 0)


func test_auction_validation_rejects_inverted_bands_and_countdowns() -> void:
	var rules: Dictionary = Data.table("auction")
	assert_eq(AuctionModel.validate_rules(rules), "")
	rules["bid_increments"][1]["minimum_bid"] = 0
	assert_true(AuctionModel.validate_rules(rules).contains("increment"))
	rules = Data.table("auction")
	rules["countdown_seconds"]["sold"] = 5.0
	assert_true(AuctionModel.validate_rules(rules).contains("countdown"))
