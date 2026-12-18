class_name AuctionModel
extends RefCounted
## Resolves one ascending auction, including seeded rival reactions and settlement.

enum State { OPEN, GOING_ONCE, GOING_TWICE, SOLD, PASSED }
enum Event { BID_PLACED, STATE_CHANGED, PLAYER_PASSED, TELL }

const PLAYER_ID: StringName = &"player"
const SIZE_KEYS: Dictionary[StringName, String] = {&"S": "small", &"M": "medium", &"L": "large"}

var state: State = State.OPEN
var price: int
var high_bidder: StringName
var player_passed: bool
var elapsed: float

var _opening_bid: int
var _increments: Array
var _countdown: PackedFloat64Array
var _last_bid_at: float
var _rival_spacing: float
var _rivals_can_bid_at: float
var _funds: Dictionary[StringName, int] = {}
var _eligible_openings: Dictionary[StringName, int] = {}
var _rivals: Dictionary[StringName, RivalBrain] = {}
var _rival_ids: Array[StringName] = []
var _rival_due: Dictionary[StringName, float] = {}
var _events: Array[Dictionary] = []


func _init(
	rules: Dictionary,
	unit_size: StringName,
	player_cash: int,
	rivals: Array[RivalBrain] = [],
	rival_balances: Dictionary[StringName, int] = {}
) -> void:
	## Pass the previous lot's remaining balances to preserve daily budgets.
	var opening: Dictionary = rules["opening_bid"]
	_opening_bid = opening[SIZE_KEYS[unit_size]]
	_increments = rules["bid_increments"].duplicate(true)
	var countdown: Dictionary = rules["countdown_seconds"]
	# Thresholds are indexed by the state reached at that time.
	_countdown = PackedFloat64Array([
		0.0, countdown["going_once"], countdown["going_twice"], countdown["sold"]
	])
	_rival_spacing = rules["rival_bid_spacing_seconds"]
	_funds[PLAYER_ID] = player_cash
	for rival: RivalBrain in rivals:
		assert(rival.id != &"" and not _funds.has(rival.id), "Expected a unique rival id")
		_funds[rival.id] = clampi(rival_balances.get(rival.id, rival.daily_budget), 0, rival.daily_budget)
		_rivals[rival.id] = rival
		_rival_ids.append(rival.id)
		var cheapest_opening: int = 0
		for size: StringName in SIZE_KEYS:
			if rival.allows_size(size):
				var amount: int = opening[SIZE_KEYS[size]]
				cheapest_opening = amount if cheapest_opening == 0 else mini(amount, cheapest_opening)
		_eligible_openings[rival.id] = cheapest_opening
	# Deadline ties have a stable order even when profiles are registered in a different order.
	_rival_ids.sort()
	for id: StringName in _rival_ids:
		_record_budget_tell(id)
	_schedule_rivals()


static func validate_rules(rules: Dictionary) -> String:
	var increments: Array = rules["bid_increments"]
	if int(increments[0]["minimum_bid"]) != 0:
		return "auction: bid increments must start at zero"
	for index: int in range(1, increments.size()):
		if int(increments[index]["minimum_bid"]) <= int(increments[index - 1]["minimum_bid"]):
			return "auction: bid increment thresholds must be strictly ascending"
	var countdown: Dictionary = rules["countdown_seconds"]
	if not (0.0 < countdown["going_once"] and countdown["going_once"] < countdown["going_twice"]
			and countdown["going_twice"] < countdown["sold"]):
		return "auction: countdown thresholds must be positive and strictly ascending"
	return ""


func is_finished() -> bool:
	return state == State.SOLD or state == State.PASSED


func next_price() -> int:
	return _opening_bid if high_bidder == &"" else _price_after(price)


func remaining_funds(bidder_id: StringName) -> int:
	return _funds.get(bidder_id, 0)


func drain_events() -> Array[Dictionary]:
	var events: Array[Dictionary] = _events
	_events = []
	return events


func pass_player() -> bool:
	## An accepted bid stays binding if the player passes while leading.
	if player_passed or is_finished():
		return false
	player_passed = true
	_events.append({"type": Event.PLAYER_PASSED, "at": elapsed})
	return true


func place_bid(bidder_id: StringName) -> bool:
	var offer: int = next_price()
	if (is_finished() or bidder_id == high_bidder or not _funds.has(bidder_id)
			or _funds[bidder_id] < offer):
		return false
	var rival: RivalBrain = _rivals.get(bidder_id)
	if rival == null:
		if player_passed:
			return false
	elif (_rival_due.get(bidder_id, INF) > elapsed or _rivals_can_bid_at > elapsed
			or (rival.waits_for_going_twice and state != State.GOING_TWICE)):
		return false

	price = offer
	high_bidder = bidder_id
	_last_bid_at = elapsed
	_events.append({
		"type": Event.BID_PLACED, "at": elapsed, "bidder_id": bidder_id,
		"price": price, "previous_state": state
	})
	if state != State.OPEN:
		_change_state(State.OPEN)
	if rival != null:
		_rivals_can_bid_at = elapsed + _rival_spacing
		_record_tell(bidder_id, rival.bid_tell())
	_schedule_rivals()
	return true


func tick(delta: float) -> void:
	## Process deadlines in order so coarse frames cannot skip rival reactions or countdown words.
	if not is_finite(delta) or delta <= 0.0:
		return
	var target: float = elapsed + delta
	while not is_finished():
		var count_at: float = _last_bid_at + _countdown[state + 1]
		var event_at: float = count_at
		var bidder: StringName = &""
		for id: StringName in _rival_ids:
			var due: float = maxf(_rival_due.get(id, INF), _rivals_can_bid_at)
			if due < event_at:
				event_at = due
				bidder = id
		if event_at > target:
			elapsed = target
			return
		elapsed = event_at
		if bidder != &"":
			if not place_bid(bidder):
				_rival_due.erase(bidder)
		elif state == State.GOING_TWICE:
			_settle()
		else:
			_change_state(State.GOING_ONCE if state == State.OPEN else State.GOING_TWICE)


func debug_set_cash(amount: int) -> int:
	if OS.is_debug_build() and not is_finished():
		# A leading bid remains binding through later debug cash changes.
		_funds[PLAYER_ID] = maxi(amount, price if high_bidder == PLAYER_ID else 0)
		_schedule_rivals()
	return remaining_funds(PLAYER_ID)


func debug_settle(winner: StringName) -> void:
	if not OS.is_debug_build() or is_finished():
		return
	if winner != high_bidder:
		var offer: int = next_price()
		if not _rivals.has(winner) or remaining_funds(winner) < offer:
			return
		high_bidder = winner
		price = offer
	_settle()


func _settle() -> void:
	if high_bidder == &"":
		_change_state(State.PASSED)
		return
	_funds[high_bidder] -= price
	_change_state(State.SOLD)
	if _rivals.has(high_bidder):
		_record_budget_tell(high_bidder)


func _price_after(amount: int) -> int:
	for index: int in range(_increments.size() - 1, -1, -1):
		var band: Dictionary = _increments[index]
		if amount >= int(band["minimum_bid"]):
			return amount + int(band["amount"])
	return amount


func _schedule_rivals() -> void:
	_rival_due.clear()
	var offer: int = next_price()
	var following_offer: int = _price_after(offer)
	for id: StringName in _rival_ids:
		var rival: RivalBrain = _rivals[id]
		var budget: int = _funds[id]
		_record_tell(id, rival.offer_tell(offer, following_offer, budget))
		if id == high_bidder or not rival.can_afford(offer, budget):
			continue
		var later_offer: int = offer
		for step: int in rival.quick_bid_count:
			# Each later bid of hers requires somebody else to raise the price in between.
			later_offer = _price_after(_price_after(later_offer))
		var delay: float = rival.reaction_delay(later_offer, budget)
		if rival.waits_for_going_twice:
			delay += _countdown[State.GOING_TWICE]
		_rival_due[id] = elapsed + delay


func _change_state(next_state: State) -> void:
	state = next_state
	_events.append({
		"type": Event.STATE_CHANGED, "at": elapsed, "state": state,
		"bidder_id": high_bidder, "price": price
	})


func _record_tell(id: StringName, tell: StringName) -> void:
	if tell != &"":
		_events.append({"type": Event.TELL, "at": elapsed, "bidder_id": id, "tell": tell})


func _record_budget_tell(id: StringName) -> void:
	_record_tell(id, _rivals[id].budget_tell(_funds[id], _eligible_openings[id]))
