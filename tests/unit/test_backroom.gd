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
