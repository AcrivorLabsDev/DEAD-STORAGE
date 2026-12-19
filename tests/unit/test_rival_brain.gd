extends TestCase
## Exercises rival profiles against both generated units and controlled bidding sequences.

const PROFILES: Array[StringName] = [&"marlene", &"duke", &"hollis"]


func test_valuation_applies_seeded_noise_category_and_cursed_biases() -> void:
	var table: Dictionary = Data.table("rivals")
	table["rivals"]["marlene"]["cursed_multiplier"] = 1.25
	table["rivals"]["marlene"]["tell_probabilities"]["look_around"] = 1.0
	var unit: UnitData = _unit(&"M", 200)
	unit.boxes[0].add_normal(&"stilllife_023", 100)
	unit.boxes[0].add_normal(&"mythology_020", 100)
	unit.boxes[0].cursed_item_id = &"margaret"
	unit.boxes[0].collector_base_price = 800
	var noise: float = _stream("APPRAISAL").randf_range(0.85, 1.15)
	var marlene: RivalBrain = RivalBrain.new(&"marlene", table, unit, _stream("APPRAISAL"))
	assert_almost_eq(marlene.valuation, unit.true_value * 1.6 * 1.25 * noise)
	assert_almost_eq(marlene.bid_cap, marlene.valuation * 0.7)
	assert_eq(marlene.take_peek_tell(), &"look_around")
	assert_eq(marlene.take_peek_tell(), &"")

	var duke: RivalBrain = RivalBrain.new(&"duke", table, unit, _stream("APPRAISAL"))
	assert_almost_eq(duke.valuation, unit.true_value * noise)
	assert_eq(duke.take_peek_tell(), &"")


func test_marlene_uses_two_fast_reactions_only_if_answered() -> void:
	var table: Dictionary = Data.table("rivals")
	var unit: UnitData = _unit(&"M", 600)
	var marlene: RivalBrain = RivalBrain.new(&"marlene", table, unit, _stream("QUICK"))
	var rules: Dictionary = Data.table("auction")
	var balances: Dictionary[StringName, int] = {&"marlene": 100}
	var auction: AuctionModel = AuctionModel.new(rules, &"M", 200, [marlene], balances)
	auction.tick(1.0)
	assert_eq(auction.price, 0)
	auction.tick(1.1)
	assert_eq(auction.price, 50)
	assert_false(auction.place_bid(&"marlene"))
	assert_true(auction.place_bid(AuctionModel.PLAYER_ID))
	var counter_at: float = auction.elapsed
	auction.tick(0.59)
	assert_eq(auction.price, 60)
	auction.tick(0.21)
	assert_eq(auction.price, 70)
	var bids: Array[Dictionary] = _events_by_type(auction.drain_events(), AuctionModel.Event.BID_PLACED)
	assert_true(float(bids[-1]["at"]) - counter_at <= 0.8)
	assert_true(auction.place_bid(AuctionModel.PLAYER_ID))
	counter_at = auction.elapsed
	auction.tick(0.81)
	assert_eq(auction.high_bidder, &"marlene")
	assert_eq(auction.price, 90)
	bids = _events_by_type(auction.drain_events(), AuctionModel.Event.BID_PLACED)
	assert_true(float(bids[-1]["at"]) - counter_at <= 0.8)
	assert_true(auction.place_bid(AuctionModel.PLAYER_ID))
	auction.tick(8.0)
	assert_eq(auction.high_bidder, AuctionModel.PLAYER_ID)
	assert_eq(auction.remaining_funds(&"marlene"), 100)


func test_pass_leaves_rivals_active_and_settlement_carries_across_lots() -> void:
	var rules: Dictionary = Data.table("auction")
	var table: Dictionary = Data.table("rivals")
	table["rivals"]["hollis"]["tell_probabilities"]["sit"] = 1.0
	var unit: UnitData = _unit(&"M", 450)
	var rng: RandomNumberGenerator = _stream("BALANCES")
	var hollis: RivalBrain = RivalBrain.new(&"hollis", table, unit, rng)
	var balances: Dictionary[StringName, int] = {&"hollis": 50}
	var first: AuctionModel = AuctionModel.new(rules, &"M", 400, [hollis], balances)
	assert_true(first.pass_player())
	assert_false(first.place_bid(&"hollis"))
	first.tick(5.5)
	assert_eq(first.state, AuctionModel.State.GOING_TWICE)
	first.tick(2.5)
	assert_eq(first.high_bidder, &"hollis")
	assert_eq(first.remaining_funds(&"hollis"), 50)
	assert_false(first.place_bid(AuctionModel.PLAYER_ID))
	first.tick(8.0)
	assert_eq(first.state, AuctionModel.State.SOLD)
	assert_eq(first.remaining_funds(&"hollis"), 0)
	assert_eq(first.remaining_funds(AuctionModel.PLAYER_ID), 400)
	assert_eq(balances[&"hollis"], 50)
	var first_tells: Array[Dictionary] = _events_by_type(first.drain_events(), AuctionModel.Event.TELL)
	assert_has(first_tells.map(func(event: Dictionary) -> StringName: return event["tell"]), &"sit")

	balances[&"hollis"] = first.remaining_funds(&"hollis")
	var next: AuctionModel = AuctionModel.new(
		rules, &"M", 400, [RivalBrain.new(&"hollis", table, unit, rng)], balances
	)
	var tells: Array[Dictionary] = _events_by_type(next.drain_events(), AuctionModel.Event.TELL)
	assert_eq(tells.map(func(event: Dictionary) -> StringName: return event["tell"]), [&"sit"])
	next.tick(16.0)
	assert_eq(next.state, AuctionModel.State.PASSED)


func test_hollis_skips_small_units_even_after_going_twice() -> void:
	var unit: UnitData = _unit(&"S", 1000)
	var hollis: RivalBrain = RivalBrain.new(&"hollis", Data.table("rivals"), unit, _stream("SMALL"))
	var auction: AuctionModel = AuctionModel.new(Data.table("auction"), &"S", 1000, [hollis])
	auction.tick(6.0)
	assert_eq(auction.state, AuctionModel.State.GOING_TWICE)
	assert_false(auction.place_bid(&"hollis"))
	auction.tick(2.0)
	assert_eq(auction.state, AuctionModel.State.PASSED)


func test_rival_spacing_survives_a_player_counter_and_coarse_ticks() -> void:
	var rules: Dictionary = Data.table("auction")
	rules["rival_bid_spacing_seconds"] = 1.5
	var table: Dictionary = Data.table("rivals")
	var unit: UnitData = _unit(&"M", 500)
	var rng: RandomNumberGenerator = _stream("SPACING")
	var rivals: Array[RivalBrain] = [
		RivalBrain.new(&"duke", table, unit, rng), RivalBrain.new(&"marlene", table, unit, rng)
	]
	var auction: AuctionModel = AuctionModel.new(rules, &"M", 400, rivals)
	auction.tick(1.0)
	assert_eq(auction.high_bidder, &"duke")
	assert_true(auction.place_bid(AuctionModel.PLAYER_ID))
	auction.tick(120.0)
	var bids: Array[Dictionary] = _events_by_type(auction.drain_events(), AuctionModel.Event.BID_PLACED)
	var last_rival_at: float = -INF
	for event: Dictionary in bids:
		if event["bidder_id"] == AuctionModel.PLAYER_ID:
			continue
		var at: float = event["at"]
		assert_true(at - last_rival_at >= 1.5 - 0.00001)
		last_rival_at = at
	assert_true(bids.size() > 3)
	assert_eq(auction.state, AuctionModel.State.SOLD)

	rules = Data.table("auction")
	var coarse: AuctionModel = _full_lot(rules, table, unit, "COARSE")
	var fine: AuctionModel = _full_lot(rules, table, unit, "COARSE")
	coarse.tick(120.0)
	for step: int in 480:
		fine.tick(0.25)
	assert_eq(coarse.drain_events(), fine.drain_events())
	assert_eq(coarse.high_bidder, fine.high_bidder)


func test_three_lots_carry_player_cash_and_each_rival_balance() -> void:
	var rules: Dictionary = Data.table("auction")
	var table: Dictionary = Data.table("rivals")
	var rng: RandomNumberGenerator = _stream("THREE-LOTS")
	var units: Array[UnitData] = [_unit(&"S", 22), _unit(&"M", 200), _unit(&"L", 900)]
	var cash: int = Data.table("economy")["starting_cash"]
	var balances: Dictionary[StringName, int] = {}
	for lot_index: int in units.size():
		var unit: UnitData = units[lot_index]
		var rivals: Array[RivalBrain] = []
		for id: StringName in PROFILES:
			rivals.append(RivalBrain.new(id, table, unit, rng))
		var auction: AuctionModel = AuctionModel.new(rules, unit.size, cash, rivals, balances)
		_drive(auction, lot_index == 1)
		assert_eq(auction.state, AuctionModel.State.SOLD)
		if lot_index == 0:
			assert_eq(auction.high_bidder, AuctionModel.PLAYER_ID)
			assert_eq(auction.price, 25)
		if lot_index == 1:
			assert_has(PROFILES, auction.high_bidder)
		var player_charge: int = auction.price if auction.high_bidder == AuctionModel.PLAYER_ID else 0
		assert_eq(auction.remaining_funds(AuctionModel.PLAYER_ID), cash - player_charge)
		cash = auction.remaining_funds(AuctionModel.PLAYER_ID)
		for rival: RivalBrain in rivals:
			var charge: int = auction.price if auction.high_bidder == rival.id else 0
			assert_eq(auction.remaining_funds(rival.id), balances.get(rival.id, rival.daily_budget) - charge)
			balances[rival.id] = auction.remaining_funds(rival.id)


func test_profiles_replay_1000_seeded_auctions_each_and_respect_limits() -> void:
	var rules: Dictionary = Data.table("auction")
	var table: Dictionary = Data.table("rivals")
	var tables: Dictionary = {}
	for table_id: String in UnitGenerator.TABLE_IDS:
		tables[table_id] = Data.table(table_id)
	var generator: UnitGenerator = UnitGenerator.new(tables)
	for id: StringName in PROFILES:
		var rival_bids: int = 0
		for sample: int in 1000:
			var seed_code: String = "AUCTION-%04d" % sample
			var unit: UnitData = generator.generate(seed_code, 1, 1, sample % 3)
			var brain: RivalBrain = RivalBrain.new(id, table, unit, _stream(seed_code))
			var replay: RivalBrain = RivalBrain.new(id, table, unit, _stream(seed_code))
			var balance: int = sample % 101 if sample % 5 == 0 else brain.daily_budget
			var balances: Dictionary[StringName, int] = {}
			balances[id] = balance
			var auction: AuctionModel = AuctionModel.new(rules, unit.size, 400, [brain], balances)
			var repeat: AuctionModel = AuctionModel.new(rules, unit.size, 400, [replay], balances)
			assert_eq(replay.valuation, brain.valuation)
			_drive(auction, sample % 3 == 0)
			_drive(repeat, sample % 3 == 0)
			var events: Array[Dictionary] = auction.drain_events()
			assert_eq(repeat.drain_events(), events)
			assert_true(auction.is_finished())
			var last_bidder: StringName = &""
			var last_rival_at: float = -INF
			for bid: Dictionary in _events_by_type(events, AuctionModel.Event.BID_PLACED):
				assert_ne(last_bidder, bid["bidder_id"])
				last_bidder = bid["bidder_id"]
				if last_bidder == id:
					rival_bids += 1
					assert_true(int(bid["price"]) <= balance and int(bid["price"]) <= brain.bid_cap)
					assert_true(float(bid["at"]) - last_rival_at >= 0.5)
					last_rival_at = bid["at"]
					if id == &"hollis":
						assert_eq(bid["previous_state"], AuctionModel.State.GOING_TWICE)
						assert_ne(unit.size, &"S")
				else:
					assert_true(int(bid["price"]) <= 400)
			var rival_spend: int = auction.price if auction.high_bidder == id else 0
			assert_eq(auction.remaining_funds(id), balance - rival_spend)
		assert_true(rival_bids > 0)


func test_duke_warns_one_bid_before_folding_near_sixty_percent() -> void:
	var rules: Dictionary = Data.table("auction")
	var table: Dictionary = Data.table("rivals")
	var ratios: float = 0.0
	var tells: int = 0
	for sample: int in 1000:
		var unit: UnitData = _unit(&"M", 250 + sample % 380)
		var duke: RivalBrain = RivalBrain.new(&"duke", table, unit, _stream("DUKE-%04d" % sample))
		var auction: AuctionModel = AuctionModel.new(rules, &"M", 500, [duke])
		_drive(auction, false)
		var warned: bool = false
		var missed_tell: bool = true
		var price_at_tell: int = -1
		var last_bid: int = 0
		var fold_offer: int = 0
		for event: Dictionary in auction.drain_events():
			if event.get("tell") == &"step_back":
				assert_false(warned)
				warned = true
				price_at_tell = last_bid
			elif event["type"] == AuctionModel.Event.BID_PLACED:
				var bid_price: int = event["price"]
				if bid_price > duke.bid_cap:
					assert_eq(event["bidder_id"], AuctionModel.PLAYER_ID)
					fold_offer = bid_price
					break
				if warned and price_at_tell == last_bid:
					missed_tell = false
					assert_true(bid_price <= duke.bid_cap)
					var following_offer: int = bid_price + (25 if bid_price >= 200 else 10)
					assert_true(following_offer > duke.bid_cap)
				last_bid = bid_price
		if fold_offer == 0:
			# The called price can exceed Duke's cap without a bidder accepting it.
			fold_offer = auction.next_price()
			assert_true(fold_offer > duke.bid_cap)
		ratios += fold_offer / duke.valuation
		tells += int(not missed_tell)
		assert_eq(auction.state, AuctionModel.State.SOLD)
	var mean: float = ratios / 1000.0
	print("Duke: mean first unaffordable offer %.2f%% of valuation; %d/1000 advance tells." % [
		mean * 100.0, tells
	])
	assert_true(mean >= 0.55 and mean <= 0.65)
	assert_true(tells >= 900)


func test_profile_validation_checks_ranges_and_references() -> void:
	var tables: Dictionary = {}
	for id: String in ["rivals", "items_normal", "cursed_items"]:
		tables[id] = Data.table(id)
	assert_eq(RivalBrain.validate_profiles(tables), "")
	tables["rivals"]["rivals"]["duke"]["reaction_seconds"] = [1.0, 0.6]
	assert_true(RivalBrain.validate_profiles(tables).contains("inverted reaction range"))
	tables["rivals"] = Data.table("rivals")
	tables["rivals"]["item_categories"]["absent_item"] = "antiques"
	assert_true(RivalBrain.validate_profiles(tables).contains("unknown categorized item"))


func _drive(auction: AuctionModel, pass_at_open: bool) -> void:
	if pass_at_open:
		auction.pass_player()
	for step: int in 480:
		if not pass_at_open:
			auction.place_bid(AuctionModel.PLAYER_ID)
		auction.tick(0.25)
		if auction.is_finished():
			return


func _events_by_type(events: Array[Dictionary], type: AuctionModel.Event) -> Array[Dictionary]:
	var matches: Array[Dictionary] = []
	for event: Dictionary in events:
		if event["type"] == type:
			matches.append(event)
	return matches


func _full_lot(rules: Dictionary, table: Dictionary, unit: UnitData, seed_code: String) -> AuctionModel:
	var stream: RandomNumberGenerator = _stream(seed_code)
	var rivals: Array[RivalBrain] = []
	for id: StringName in PROFILES:
		rivals.append(RivalBrain.new(id, table, unit, stream))
	return AuctionModel.new(rules, unit.size, 400, rivals)


func _unit(size: StringName, value: int) -> UnitData:
	var unit: UnitData = UnitData.new(0.5)
	unit.size = size
	var box: BoxData = BoxData.new()
	box.add_normal(&"toolbox", value)
	unit.boxes.append(box)
	return unit


func _stream(seed_code: String) -> RandomNumberGenerator:
	return RunRandom.stream(seed_code, 1, 1, "auction")
