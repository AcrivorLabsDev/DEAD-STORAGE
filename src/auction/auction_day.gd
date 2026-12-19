class_name AuctionDay
extends Node
## Connects the seeded lot model to the day's shared cash, budgets and won inventory.

signal event_played(event: Dictionary)
signal lot_settled(winner: StringName, price: int)

var model: AuctionModel
var brains: Array[RivalBrain] = []
var profiles: Dictionary
var active: bool:
	get:
		return _bidding and not model.is_finished()

var _rules: Dictionary
var _rival_table: Dictionary
var _balances: Dictionary[StringName, int] = {}
var _bidding: bool
var _unit: UnitData
var _unit_id: StringName


func setup(rules: Dictionary, rival_table: Dictionary) -> void:
	_rules = rules
	_rival_table = rival_table
	profiles = rival_table["rivals"]


func stage(unit: UnitData, unit_id: StringName, unit_number: int) -> void:
	cancel()
	_unit = unit
	_unit.unit_number = unit_number
	_unit_id = unit_id
	var rng: RandomNumberGenerator = Rng.stream("auction")
	for id: StringName in profiles:
		brains.append(RivalBrain.new(id, _rival_table, unit, rng))


func cancel() -> void:
	_bidding = false
	model = null
	brains.clear()


func open_bidding() -> void:
	if _unit == null or model != null or brains.is_empty():
		return
	model = AuctionModel.new(_rules, _unit.size, RunState.cash, brains, _balances)
	_bidding = true
	_publish_events()


func advance(delta: float) -> void:
	if active:
		model.tick(delta)
		_publish_events()


func bid() -> bool:
	if not active or not model.place_bid(AuctionModel.PLAYER_ID):
		return false
	_publish_events()
	return true


func pass_unit() -> bool:
	if not active or not model.pass_player():
		return false
	_publish_events()
	return true


func bidder_key(bidder: StringName) -> StringName:
	if bidder == AuctionModel.PLAYER_ID:
		return &"AUCTION_YOU"
	if bidder == &"":
		return &"AUCTION_NO_BIDDER"
	return StringName(profiles[bidder]["name_key"])


func rival_balance(rival: RivalBrain) -> int:
	if model != null:
		return model.remaining_funds(rival.id)
	return _balances.get(rival.id, rival.daily_budget)


func debug_set_cash(amount: int) -> void:
	if active:
		RunState.cash = model.debug_set_cash(amount)
	else:
		RunState.cash = amount


func debug_settle(force_rival: bool) -> void:
	if not active:
		return
	if force_rival:
		for rival: RivalBrain in brains:
			if rival.id == model.high_bidder or model.remaining_funds(rival.id) >= model.next_price():
				model.debug_settle(rival.id)
				_publish_events()
				return
	else:
		model.debug_settle(model.high_bidder)
		_publish_events()


func _publish_events() -> void:
	for event: Dictionary in model.drain_events():
		event_played.emit(event)
	if not model.is_finished():
		return
	_bidding = false
	RunState.change_cash(model.remaining_funds(AuctionModel.PLAYER_ID) - RunState.cash, &"auction_purchase")
	for rival: RivalBrain in brains:
		_balances[rival.id] = model.remaining_funds(rival.id)
	if model.high_bidder == AuctionModel.PLAYER_ID:
		RunState.won_units.append(_unit)
		Events.unit_won.emit(_unit_id, model.price)
	lot_settled.emit(model.high_bidder, model.price)
