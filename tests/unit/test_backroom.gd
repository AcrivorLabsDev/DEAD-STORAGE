extends TestCase
## Exercises delivery, workbench, inspection and exact debug cash through the playable scene.


func test_workbench_reveals_in_order_and_back_leaves_item_available() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var previous_phase: RunState.Phase = RunState.phase
	var previous_wins: Array[UnitData] = RunState.won_units.duplicate()
	RunState.won_units.clear()
	var scene: PackedScene = load("res://src/world/backroom.tscn") as PackedScene
	var room: Backroom = scene.instantiate() as Backroom
	tree.root.add_child(room)
	var data: BoxData = BoxData.new()
	data.add_normal(&"cone", 6)
	data.add_normal(&"cone", 11)
	data.cursed_item_id = &"little_dancer"
	data.collector_base_price = 850
	var prop: BackroomProp = room._deliver_box(data, 7)
	var other_box: BackroomProp = room._deliver_box(data, 8)
	var player: StoragePlayer = room._player
	player.set_physics_process(false)
	await tree.physics_frame
	assert_eq(room.zones.contents(&"pallet").size(), 2)
	prop.activate(player)
	assert_eq(player.carried, prop)
	assert_eq(room.zones.zone_of(prop.inventory_id), &"carried")
	player.place(room._box_snap)
	assert_eq(player.carried, null)
	assert_eq(room.zones.zone_of(prop.inventory_id), &"bench_box")
	var stand: Vector3 = Vector3(0.1, 0, -1.70)
	var sight: Vector3 = prop.body.global_position + Vector3.UP * 0.198 - (stand + Vector3.UP * 1.65)
	player.teleport_to(Transform3D(Basis(Vector3.UP, atan2(-sight.x, -sight.z)), stand))
	player._pitch = atan2(sight.y, Vector2(sight.x, sight.z).length())
	await tree.physics_frame
	await tree.process_frame
	await tree.physics_frame
	player.interactor.update_focus()
	assert_eq(player.interactor.target, prop)
	player.interactor.advance(prop.cut_seconds * 0.5, true, true)
	player.interactor.advance(0.01, false, false)
	assert_eq(room._bench_item, null)
	player.interactor.advance(prop.cut_seconds, true, true)
	await tree.process_frame
	assert_true(room._open_box.visible)
	assert_eq(room.zones.capacity_left(&"bench_box"), 1)
	assert_eq(room.zones.capacity_left(&"bench_item"), 0)
	assert_false(room._can_place_box(other_box))
	var first: BackroomProp = room._bench_item
	assert_true(first != null)
	if first != null:
		first.activate(player)
		assert_eq(room._inspect._price.text, tr("BACKROOM_PRICE") % 6)
		room._finish_inspect(false)
		assert_eq(room._bench_item, first)
		assert_eq(player.carried, null)
		first.activate(player)
		room._finish_inspect(true)
		assert_eq(player.carried, first)
		assert_eq(room.zones.zone_of(first.inventory_id), &"carried")
		player._release_carry()
		assert_eq(room.zones.zone_of(first.inventory_id), &"floor")
		await tree.process_frame
		assert_eq(room._bench_item.item_data.liquidation_value, 11)
		room._bench_item.activate(player)
		room._finish_inspect(true)
		player._release_carry()
		await tree.process_frame
		assert_true(room._bench_item.item_data.cursed)
		room._bench_item.activate(player)
		assert_eq(room._inspect._price.text, tr("BACKROOM_CURSED_PRICE"))
		room._finish_inspect(true)
		await tree.process_frame
		assert_false(room._open_box.visible)
		assert_eq(room.zones.capacity_left(&"bench_item"), 1)
		assert_true(room._can_place_box(other_box))
	room.free()
	RunState.phase = previous_phase
	RunState.won_units.assign(previous_wins)


func test_delivery_overflow_and_debug_cash() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var previous_phase: RunState.Phase = RunState.phase
	var previous_cash: int = RunState.cash
	var previous_history: Array[Dictionary] = RunState.history.duplicate()
	var scene: PackedScene = load("res://src/world/backroom.tscn") as PackedScene
	var room: Backroom = scene.instantiate() as Backroom
	tree.root.add_child(room)
	var data: BoxData = BoxData.new()
	data.add_normal(&"cone", 6)
	var existing_pal: int = room.zones.contents(&"pallet").size()
	assert_eq(room._pallet_slots.size(), 12)
	var previous_overflow: int = room.zones.contents(&"overflow").size()
	for index: int in range(17 - existing_pal):
		room._deliver_box(data, 7)
	assert_eq(room.zones.contents(&"pallet").size(), 12)
	assert_eq(room.zones.contents(&"overflow").size(), previous_overflow + 5)
	var stack: Array = room._overflow_stacks[0]
	var lower: BackroomProp = stack.front()
	var top: BackroomProp = stack.back()
	assert_false(lower.accessible)
	assert_true(top.accessible)
	top.activate(room._player)
	assert_eq(room._player.carried, top)
	assert_eq(room.zones.contents(&"overflow").size(), previous_overflow + 4)
	assert_true(lower.accessible)
	room._give_cash()
	assert_eq(RunState.cash, previous_cash + 1000)
	assert_eq(RunState.history.back()["delta"], 1000)
	assert_eq(room._cash.text, tr("BACKROOM_CASH") % RunState.cash)
	room.free()
	RunState.phase = previous_phase
	RunState.cash = previous_cash
	RunState.history.assign(previous_history)


func test_station_payout_rejection_and_burn_confirmation() -> void:
	var previous_phase: RunState.Phase = RunState.phase
	var previous_cash: int = RunState.cash
	var previous_history: Array[Dictionary] = RunState.history.duplicate()
	var previous_earnings: int = RunState.liquidation_earnings()
	var room: Backroom = _open_backroom()
	var player: StoragePlayer = room._player
	var chute: BackroomStation = room._stations[&"chute"]
	var incinerator: BackroomStation = room._stations[&"incinerator"]

	var sale: BackroomProp = _carry_item(room, 45)
	assert_true(chute.use_drop_action)
	chute.activate(player)
	assert_eq(player.carried, null)
	assert_eq(RunState.cash, previous_cash + 45)
	assert_eq(RunState.history.back()["reason"], &"chute_sale")
	assert_eq(RunState.history.back()["delta"], 45)
	assert_eq(RunState.liquidation_earnings(), previous_earnings + 45)
	assert_true(room._payout.visible)
	assert_eq(room._payout.text, "+$45")
	assert_eq(room.zones.zone_of(sale.inventory_id), &"")

	var cursed: BackroomProp = _carry_item(room, 91, true)
	chute.activate(player)
	assert_eq(player.carried, null)
	assert_eq(RunState.cash, previous_cash + 45)
	assert_eq(RunState.history.size(), previous_history.size() + 1)
	assert_eq(room.zones.zone_of(cursed.inventory_id), &"floor")
	assert_false(cursed.body.is_queued_for_deletion())
	assert_true(cursed.body.linear_velocity.z > 0.0)

	var valuable: BackroomProp = _carry_item(room, 60)
	incinerator.activate(player)
	assert_eq(room.zones.zone_of(valuable.inventory_id), &"incinerator")
	assert_true(incinerator.can_interact(player))
	assert_eq(incinerator.hold_seconds, 1.0)
	player.interactor.set_focus(incinerator)
	player.interactor.advance(0.5, true, true)
	player.interactor.advance(0.01, false, false)
	assert_eq(incinerator.process_key, &"BACKROOM_BURN")
	player.interactor.advance(1.0, true, true)
	assert_eq(incinerator.process_key, &"BACKROOM_BURN_CONFIRM")
	assert_false(valuable.body.is_queued_for_deletion())
	player.interactor.set_focus(null)
	assert_eq(incinerator.process_key, &"BACKROOM_BURN")
	incinerator.activate(player)
	incinerator.activate(player)
	assert_true(valuable.body.is_queued_for_deletion())
	assert_eq(room.zones.capacity_left(&"incinerator"), 1)
	assert_eq(RunState.cash, previous_cash + 45)

	assert_true(cursed.take_inspected(player))
	incinerator.activate(player)
	assert_eq(incinerator.loaded_item(), cursed)
	room._incinerator_retrieve.activate(player)
	assert_eq(room._inspected, cursed)
	room._finish_inspect(true)
	assert_eq(player.carried, cursed)
	assert_true(cursed.body.visible)
	assert_eq(room.zones.capacity_left(&"incinerator"), 1)
	incinerator.activate(player)
	incinerator.activate(player)
	incinerator.activate(player)
	assert_true(cursed.body.is_queued_for_deletion())
	assert_eq(RunState.history.size(), previous_history.size() + 1)

	room.free()
	RunState.phase = previous_phase
	RunState.cash = previous_cash
	RunState.history.assign(previous_history)


func test_storage_and_next_day_restore_serialized_items_and_boxes() -> void:
	var previous_phase: RunState.Phase = RunState.phase
	var previous_week: int = RunState.week
	var previous_day: int = RunState.day
	var previous_inventory: Dictionary = RunState.backroom_inventory
	RunState.backroom_inventory = {}
	var room: Backroom = _open_backroom()
	var player: StoragePlayer = room._player
	var tree: SceneTree = room.get_tree()
	await tree.physics_frame
	await tree.physics_frame
	for zone_id: StringName in [&"shelf_a_top", &"shelf_a_bottom", &"shelf_b_top", &"shelf_b_bottom", &"locker", &"freezer", &"drain"]:
		var station: BackroomStation = room._stations[zone_id]
		var capacity: int = room.zones.capacity_left(zone_id)
		assert_eq(station.slots.size(), capacity)
		for value: int in range(capacity):
			var prop: BackroomProp = _carry_item(room, value + 2)
			station.activate(player)
			assert_eq(room.zones.zone_of(prop.inventory_id), zone_id)
		assert_eq(room.zones.capacity_left(zone_id), 0)

	var freezer: BackroomStation = room._stations[&"freezer"]
	var cold_item: BackroomProp = freezer.loaded_item()
	if cold_item != null:
		assert_false(cold_item.body.visible)
	var extra: BackroomProp = _carry_item(room, 11)
	freezer.activate(player)
	assert_eq(freezer.prompt_key, &"BACKROOM_FREEZER_FULL")
	assert_eq(player.carried, extra)
	assert_eq(room.zones.zone_of(extra.inventory_id), &"carried")
	player._release_carry()

	var box: BoxData = BoxData.new()
	box.add_normal(&"cone", 17)
	box.cursed_item_id = &"little_dancer"
	box.collector_base_price = 850
	var sealed: BackroomProp = room._deliver_box(box, 7)
	sealed.activate(player)
	player.place(room._box_snap)
	assert_eq(room.zones.zone_of(sealed.inventory_id), &"bench_box")
	room._pending_items.assign(box.reveal(room._normal_catalog, room._cursed_catalog))
	room._reveal_next_item()
	RunState.backroom_inventory = JSON.parse_string(JSON.stringify(room._capture_inventory()))
	room.free()

	RunState.day = 5
	RunState.advance_day()
	assert_eq(RunState.day, 1)
	assert_eq(RunState.week, previous_week + 1)
	room = _open_backroom()
	var restored_box: BackroomProp = room._pallet_boxes.keys()[0]
	assert_eq(restored_box.unit_number, 7)
	assert_eq(restored_box.box_data.to_dict(), box.to_dict())
	assert_eq(room.zones.contents(&"floor").size(), 1)
	assert_eq(room.zones.contents(&"drain").size(), 1)
	assert_eq(room.zones.contents(&"locker").size(), 2)
	assert_eq(room.zones.contents(&"shelf_a_top").size(), 3)
	assert_eq(room._bench_item.item_data.liquidation_value, 17)
	assert_true(room._pending_items[0].cursed)

	freezer = room._stations[&"freezer"]
	freezer.activate(room._player)
	assert_eq(room._inspected, freezer.loaded_item())
	room._finish_inspect(true)
	assert_eq(room.zones.capacity_left(&"freezer"), 1)
	assert_eq(room._player.carried.item_data.liquidation_value, 2)
	room.free()
	RunState.phase = previous_phase
	RunState.week = previous_week
	RunState.day = previous_day
	RunState.backroom_inventory = previous_inventory


func test_breaker_trip_and_hold_to_reset_preserve_switches() -> void:
	var previous_phase: RunState.Phase = RunState.phase
	var room: Backroom = _open_backroom()
	room._toggle_overhead(room._player)
	assert_false(room._overhead.visible)
	assert_true(room._shelf_light.visible)
	room.zones.set_light_source(&"battery_lantern", [&"shelf_b_top"], false, true)
	room._trip_breaker()
	assert_false(room._overhead.visible)
	assert_false(room._rear_fill.visible)
	assert_false(room._shelf_light.visible)
	assert_true(&"lit" in room.zones.properties(&"shelf_b_top"))
	assert_true(&"cold" in room.zones.properties(&"freezer"))

	var interactor: PlayerInteractor = room._player.interactor
	interactor.set_focus(room._breaker)
	interactor.advance(0.7, true, true)
	interactor.advance(0.1, false, false)
	assert_false(room.zones.power_on)
	interactor.advance(1.0, true, true)
	assert_true(room.zones.power_on)
	assert_false(room._overhead.visible)
	assert_true(room._shelf_light.visible)
	room._toggle_all_lights()
	assert_false(room._shelf_light.visible)
	assert_true(&"dark" in room.zones.properties(&"shelf_b_top"))
	room._toggle_all_lights()
	assert_true(room._overhead.visible)
	assert_true(room._shelf_light.visible)
	assert_true(room._overhead.light_energy < room._tube_energy)
	room.free()
	RunState.phase = previous_phase


func test_station_targets_are_reachable_from_the_aisle() -> void:
	var previous_phase: RunState.Phase = RunState.phase
	var room: Backroom = _open_backroom()
	var player: StoragePlayer = room._player
	_carry_item(room, 6)
	var approaches: Dictionary[StringName, Vector3] = {
		&"shelf_a_top": Vector3(1.21, 0, -2.13),
		&"shelf_a_bottom": Vector3(1.21, 0, -2.13),
		&"shelf_b_top": Vector3(-1.26, 0, 1.80),
		&"shelf_b_bottom": Vector3(-1.26, 0, 1.80),
		&"locker": Vector3(1.20, 0, -0.19),
		&"freezer": Vector3(0.9, 0, 0.99),
		&"drain": Vector3(0.41, 0, 1.06),
		&"incinerator": Vector3(0.9, 0, 2.30),
		&"chute": Vector3(-1.10, 0, -2.64),
	}
	for zone_id: StringName in approaches:
		var station: BackroomStation = room._stations[zone_id]
		await _look_at_station(player, approaches[zone_id], station)
		assert_eq(player.interactor._prompt, station.prompt_key)
	await _look_at_station(player, Vector3(-1.28, 0, 3.46), room._clock)
	assert_eq(player.interactor.target, room._clock)
	room.free()
	RunState.phase = previous_phase


func _look_at_station(player: StoragePlayer, spot: Vector3, station: Interactable) -> void:
	var sight: Vector3 = (station.get_parent() as Node3D).global_position - spot - Vector3.UP * 1.65
	player.teleport_to(Transform3D(Basis(Vector3.UP, atan2(-sight.x, -sight.z)), spot))
	player._pitch = atan2(sight.y, Vector2(sight.x, sight.z).length())
	await player.get_tree().process_frame
	await player.get_tree().physics_frame
	player.interactor.update_focus()


func _open_backroom() -> Backroom:
	var scene: PackedScene = load("res://src/world/backroom.tscn") as PackedScene
	var room: Backroom = scene.instantiate() as Backroom
	(Engine.get_main_loop() as SceneTree).root.add_child(room)
	room._player.set_physics_process(false)
	return room


func _carry_item(room: Backroom, value: int, cursed: bool = false) -> BackroomProp:
	var item: ItemData = ItemData.new()
	item.catalog_id = &"cone"
	item.asset_path = Data.table("items_normal")["items"]["cone"]["asset_path"]
	item.liquidation_value = value
	item.cursed = cursed
	var prop: BackroomProp = room._spawn_item(item, room._player.global_position + Vector3.UP)
	assert_true(prop.take_inspected(room._player))
	return prop
