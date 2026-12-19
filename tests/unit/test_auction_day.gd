extends TestCase
## Exercises the live facility handoff across three lots, with input and real settlement.


func test_three_lots_carry_cash_and_budgets_into_evening() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var previous_phase: RunState.Phase = RunState.phase
	var previous_seed: String = RunState.seed_code
	var previous_cash: int = RunState.cash
	var previous_day: int = RunState.day
	var previous_history: Array[Dictionary] = RunState.history.duplicate()
	var previous_wins: Array[UnitData] = RunState.won_units.duplicate()
	var wins: Array[Dictionary] = []
	var record_win: Callable = func(id: StringName, price: int) -> void:
		wins.append({"id": id, "price": price})
	Events.unit_won.connect(record_win)
	RunState.day = 1
	RunState.cash = 2000
	RunState.won_units.clear()
	Rng.start_run("GRAVEL-7Q4M")

	var scene: PackedScene = load("res://src/world/facility_gravel_hill.tscn") as PackedScene
	var facility: FacilityGravelHill = scene.instantiate() as FacilityGravelHill
	tree.root.add_child(facility)
	tree.current_scene = facility
	facility.set_process(false)
	facility.set_physics_process(false)
	facility._player.set_physics_process(false)
	assert_eq(facility.units.size(), 3)
	var first_unit: UnitData = facility.units[0]

	var player: StoragePlayer = facility._player
	player.equip_lit_flashlight()
	assert_true(player._lamp.visible)
	_start_bidding(facility)
	var arms: FirstPersonArms = player._view_model
	assert_true(arms.paddle_equipped)
	assert_false(player._lamp.visible)
	assert_false(player._toggle_flashlight())
	player._select_tool(2)
	assert_eq(player._tool_slot, 0)
	assert_false(player._lamp.visible)
	var bid: InputEventAction = _action(&"bid")
	facility._input(bid)
	var model: AuctionModel = facility._auction.model
	assert_eq(model.high_bidder, AuctionModel.PLAYER_ID)
	var first_offer: int = model.price
	var first_raise: Tween = arms._raise
	assert_true(first_raise != null)
	facility._input(bid)
	assert_eq(model.price, first_offer)
	assert_eq(arms._raise, first_raise)
	while not model.is_finished():
		facility._auction.advance(0.1)
		if not model.is_finished() and model.high_bidder != AuctionModel.PLAYER_ID:
			facility._input(bid)
	assert_eq(model.high_bidder, AuctionModel.PLAYER_ID)
	assert_eq(wins.size(), 1)
	if not wins.is_empty():
		assert_eq(wins[0]["price"], model.price)
		assert_true(String(wins[0]["id"]).ends_with("01"))
	assert_eq(RunState.won_units, [first_unit])
	assert_false(arms.paddle_equipped)
	assert_true(player._lamp.visible)
	player._select_tool(1)
	assert_eq(player._tool_slot, 1)
	var after_win: int = RunState.cash
	assert_eq(after_win, 2000 - model.price)
	facility._process(3.0)

	_start_bidding(facility)
	assert_eq(facility._index, 1)
	Input.action_press(&"pass_unit")
	facility._input(_action(&"pass_unit"))
	facility._update_pass(0.49)
	assert_false(facility._auction.model.player_passed)
	Input.action_release(&"pass_unit")
	facility._update_pass(0.1)
	assert_false(facility._auction.model.player_passed)
	Input.action_press(&"pass_unit")
	facility._input(_action(&"pass_unit"))
	facility._update_pass(0.5)
	Input.action_release(&"pass_unit")
	assert_true(facility._auction.model.player_passed)
	facility._input(bid)
	assert_true(facility._auction.model.high_bidder != AuctionModel.PLAYER_ID)
	facility._auction.advance(180.0)
	var second_winner: StringName = facility._auction.model.high_bidder
	assert_true(second_winner != &"" and second_winner != AuctionModel.PLAYER_ID)
	var rival_balance: int = facility._auction.model.remaining_funds(second_winner)
	assert_eq(RunState.cash, after_win)
	var far_pose: Transform3D = facility._arrival.global_transform
	far_pose.origin = Vector3(12.0, 0.02, 12.0)
	facility._player.teleport_to(far_pose)
	facility._process(3.0)
	assert_true(facility._travelling)
	await tree.create_timer(float(facility._auction_timing["travel_fade_seconds"]) + 0.1).timeout
	assert_false(facility._travelling)
	assert_true(facility._player.global_position.distance_to(facility.auction_bays[2].threshold.global_position) < 4.0)

	_start_bidding(facility)
	assert_eq(facility._index, 2)
	assert_eq(facility._auction.model.remaining_funds(second_winner), rival_balance)
	assert_true(facility._auction.pass_unit())
	facility._auction.advance(180.0)
	facility._process(3.0)
	await tree.scene_changed
	assert_eq(RunState.phase, RunState.Phase.EVENING)
	var backroom: Backroom = tree.current_scene as Backroom
	assert_true(backroom != null)
	if backroom != null:
		assert_eq(backroom.zones.contents(&"pallet").size(), first_unit.boxes.size())
		assert_eq(backroom._cash.text, tr("BACKROOM_CASH") % after_win)
		for prop: BackroomProp in backroom._pallet_boxes:
			var unit_label: Label3D = prop.body.get_node("UnitNumber") as Label3D
			assert_eq(unit_label.text, tr("LOT_SHEET_UNIT") % first_unit.unit_number)
	assert_eq(RunState.won_units, [first_unit])
	assert_eq(RunState.cash, after_win)
	assert_eq(wins.size(), 1)
	await tree.create_timer(0.6).timeout
	tree.current_scene.free()
	Events.unit_won.disconnect(record_win)
	RunState.phase = previous_phase
	RunState.day = previous_day
	RunState.cash = previous_cash
	RunState.won_units = previous_wins
	RunState.history.assign(previous_history)
	Rng.start_run(previous_seed)


func _start_bidding(facility: FacilityGravelHill) -> void:
	facility._player.teleport_to(facility.auction_bays[facility._index].threshold.global_transform)
	facility._start_peek()
	facility._skip_peek()


func _action(action: StringName) -> InputEventAction:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	return event
