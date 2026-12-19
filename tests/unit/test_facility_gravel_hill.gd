extends TestCase
## Checks that the lot wires its player HUD, preview controls and placed obstacles.


func test_lot_sprints_during_the_normal_approach_and_displays_the_equipped_stethoscope() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var previous_phase: RunState.Phase = RunState.phase
	var previous_seed: String = RunState.seed_code
	var previous_mode: Variant = Settings.preference("controls", "sprint_mode")
	Settings.set_preference("controls", "sprint_mode", "hold")
	var preview: FacilityGravelHill = _add_preview(tree)
	var player: StoragePlayer = preview.get_node("%WorldArt").get_node("%Player") as StoragePlayer
	player.set_physics_process(false)
	assert_almost_eq(player.move_speed(), Data.table("player")["walk_speed"])
	Input.action_press(&"sprint")
	assert_almost_eq(player.move_speed(), Data.table("player")["sprint_speed"])
	Input.action_release(&"sprint")

	var hud: InteractionHud = preview.get_node("%InteractionHud") as InteractionHud
	player._select_tool(1)
	assert_true(hud._stethoscope.visible)
	player._select_tool(0)
	assert_false(hud._stethoscope.visible)
	preview.free()
	RunState.phase = previous_phase
	RunState.seed_code = previous_seed
	Settings.set_preference("controls", "sprint_mode", previous_mode)


func test_full_dressing_has_hitboxes_and_keeps_the_middle_clear() -> void:
	var bay_scene: PackedScene = load("res://src/world/gravel_hill/gravel_hill_bay.tscn") as PackedScene
	var bay: GravelHillBay = bay_scene.instantiate() as GravelHillBay
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(bay)
	var unit: UnitData = UnitData.new(0.5)
	unit.archetype = &"hoarder"
	for index: int in 6:
		var box: BoxData = BoxData.new()
		box.add_normal(&"cone", 5)
		box.add_normal(&"pallet", 5)
		box.add_normal(&"mop_bucket", 5)
		unit.boxes.append(box)
	var dressing: UnitDressing = UnitDressing.new()
	bay.interior.add_child(dressing)
	dressing.populate(unit, bay.interior, RunRandom.stream("GRAVEL-7Q4M", 1, 1, "walkway"))
	for prop: Node in dressing.get_children():
		var hitbox: StaticBody3D = prop.get_node("Hitbox") as StaticBody3D
		assert_eq(hitbox.get_child_count(), 1)
		var bounds: AABB = UnitDressing._bounds(prop as Node3D, Transform3D.IDENTITY)
		assert_true(bounds.end.x <= 1.0 or bounds.position.x >= 2.0 or bounds.end.z < -1.8)
	await tree.physics_frame
	await tree.physics_frame
	var physics: PhysicsDirectSpaceState3D = bay.get_world_3d().direct_space_state
	for x: float in [0.5, 2.5]:
		var hit: Dictionary = _ray(physics, Vector3(x, 0.12, -0.58), Vector3(x, 0.12, -1.2))
		var collider: Node = hit.get("collider") as Node
		assert_true(collider != null and dressing.is_ancestor_of(collider))
	assert_true(_ray(physics, Vector3(1.5, 0.12, -0.2), Vector3(1.5, 0.12, -1.8)).is_empty())
	bay.free()


func test_office_collision_stops_at_the_front_wall_and_posts_are_solid() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var previous_phase: RunState.Phase = RunState.phase
	var previous_seed: String = RunState.seed_code
	var preview: FacilityGravelHill = _add_preview(tree)
	var art: Node3D = preview.get_node("%WorldArt") as Node3D
	await tree.physics_frame
	await tree.physics_frame
	var physics: PhysicsDirectSpaceState3D = art.get_world_3d().direct_space_state
	for prop: Vector3 in [
		Vector3(8.65, 0.5, 2.34), Vector3(-7, 0.5, 12.7),
		Vector3(-6.25, 0.5, 13.4), Vector3(-2.75, 0.5, 13.4),
	]:
		assert_false(_ray(physics, prop + Vector3(0, 0, -0.5), prop).is_empty())
	assert_true(_ray(physics, Vector3(11, 1, 3), Vector3(11, 1, 1.6)).is_empty())
	var hit: Dictionary = _ray(physics, Vector3(11, 1, 3), Vector3(11, 1, 1.0))
	assert_true(hit.has("position"))
	if hit.has("position"):
		var point: Vector3 = hit["position"]
		assert_almost_eq(point.z, 1.455, 0.015)
	preview.free()
	RunState.phase = previous_phase
	RunState.seed_code = previous_seed


func test_peek_keeps_clock_running_with_clipboard_and_blocks_the_threshold() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var previous_phase: RunState.Phase = RunState.phase
	var previous_seed: String = RunState.seed_code
	Rng.start_run("GRAVEL-7Q4M")
	var preview: FacilityGravelHill = _add_preview(tree)
	var player: StoragePlayer = preview.get_node("%WorldArt").get_node("%Player") as StoragePlayer
	var bay: GravelHillBay = preview.auction_bays[0]
	var spawn: Vector3 = bay.to_local(player.global_position)
	assert_almost_eq(spawn.x, bay.threshold.position.x)
	assert_almost_eq(spawn.z - bay.door_front(), 4.3)
	assert_true(player.global_basis.z.is_equal_approx(bay.global_basis.z))
	assert_false(bay.in_approach_zone(player.global_position, preview._timing["door_sequence"]["approach_depth"]))
	await tree.create_timer(0.1).timeout
	assert_true(preview._clock.is_stopped())
	assert_almost_eq(bay._curtain.scale.y, 1.0)
	player._select_tool(1)
	assert_false(player._lamp.visible)
	var approach: Transform3D = bay.threshold.global_transform
	approach.origin.z += 2.65
	player.teleport_to(approach)
	Input.action_press(&"move_forward")
	await tree.create_timer(0.5).timeout
	Input.action_release(&"move_forward")
	await tree.create_timer(0.25).timeout
	var before_roll: Vector2 = Vector2(player.global_position.x, player.global_position.z)
	assert_eq(player._tool_slot, 0)
	assert_true(player._lamp.visible)
	# The initial equip should happen once, even if the player toggles during opening.
	assert_true(player._toggle_flashlight())
	await preview._door.opened
	await tree.physics_frame
	await tree.physics_frame
	assert_almost_eq(Vector2(player.global_position.x, player.global_position.z).distance_to(before_roll), 0.0, 0.01)
	assert_true(preview._clock.is_stopped())
	assert_false(bay._latch.visible)
	assert_true(bay._latch.position.y > 2.0)
	assert_almost_eq(bay._curtain.scale.y, 0.025)

	Input.action_press(&"move_forward")
	await tree.create_timer(0.85).timeout
	Input.action_release(&"move_forward")
	assert_true(bay.to_local(player.global_position).z >= 0.46)
	assert_true(preview._clock.time_left > 14.0 and preview._clock.time_left <= 15.0)
	assert_false(player._lamp.visible)
	assert_true(player._toggle_flashlight())
	assert_true(player._lamp.visible)
	player._select_tool(1)
	assert_false(player._lamp.visible)
	player._select_tool(0)
	assert_true(player._lamp.visible)
	assert_true(player._toggle_flashlight())
	assert_false(player._lamp.visible)
	player._select_tool(1)

	Input.action_press(&"move_back")
	await tree.create_timer(0.45).timeout
	Input.action_release(&"move_back")
	assert_true(bay.to_local(player.global_position).z <= 0.93)

	# Use a key event to exercise the same handler as the keyboard and controller bindings.
	var key: InputEventAction = InputEventAction.new()
	key.action = &"clipboard"
	key.pressed = true
	var before: float = preview._clock.time_left
	preview._input(key)
	assert_true(preview._lot_sheet.visible)
	var paper: AudioStreamPlayer = Audio.get_child(-1) as AudioStreamPlayer
	assert_eq(paper.stream.resource_path, "res://assets/audio/ui/paper_02.wav")
	await tree.create_timer(0.25).timeout
	assert_true(preview._clock.time_left < before)
	preview._input(key)
	assert_false(preview._lot_sheet.visible)
	preview._clock.start(0.10)
	await preview.peek_finished
	assert_true(preview._clock.is_stopped())
	assert_false(preview._timer_label.visible)
	assert_false(player._lamp.visible)
	assert_eq(player._tool_slot, 1)
	assert_almost_eq(bay._curtain.scale.y, 0.025)
	Input.action_press(&"move_forward")
	await tree.create_timer(0.85).timeout
	Input.action_release(&"move_forward")
	# The door stays impassable through bidding, but the strip releases the player.
	assert_true(bay.to_local(player.global_position).z >= 0.46)
	assert_true(preview._auction.active)
	preview._next_unit()
	assert_eq(preview._index, 0)
	Input.action_press(&"move_back")
	await tree.create_timer(0.65).timeout
	Input.action_release(&"move_back")
	assert_true(bay.to_local(player.global_position).z > 0.93)
	preview._auction.advance(180.0)
	assert_true(preview._auction.model.is_finished())
	await tree.create_timer(preview._auction_timing["result_seconds"] + 0.1).timeout
	assert_eq(preview._index, 1)
	assert_almost_eq(bay._curtain.scale.y, 1.0)
	assert_true(bay._latch.visible)
	assert_eq(bay.lock.transform, bay._lock_pose)
	preview.free()
	RunState.phase = previous_phase
	RunState.seed_code = previous_seed


func _ray(physics: PhysicsDirectSpaceState3D, start: Vector3, finish: Vector3) -> Dictionary:
	return physics.intersect_ray(PhysicsRayQueryParameters3D.create(start, finish, 1))


func _add_preview(tree: SceneTree) -> FacilityGravelHill:
	var scene: PackedScene = load("res://src/world/facility_gravel_hill.tscn") as PackedScene
	var preview: FacilityGravelHill = scene.instantiate() as FacilityGravelHill
	tree.root.add_child(preview)
	return preview


func test_cast_walks_to_inspect_outside_the_player_strip_then_returns() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var previous_phase: RunState.Phase = RunState.phase
	var previous_seed: String = RunState.seed_code
	var previous_cash: int = RunState.cash
	Rng.start_run("GRAVEL-7Q4M")
	var preview: FacilityGravelHill = _add_preview(tree)
	preview.set_physics_process(false)
	preview.set_process(false)
	var bay: GravelHillBay = preview.auction_bays[0]
	var duke: AuctionRival = preview._rivals[&"duke"]
	var start: Vector3 = duke.global_position
	await tree.create_timer(0.24).timeout
	var rig: Skeleton3D = duke.skeleton
	var upper: Vector3 = rig.get_bone_global_pose(duke.bone("RightArm")).origin
	var elbow: Vector3 = rig.get_bone_global_pose(duke.bone("RightForeArm")).origin
	assert_true(absf((elbow - upper).normalized().z) < 0.30)

	preview._start_peek()
	await tree.create_timer(0.29).timeout
	assert_true(duke._walking)
	assert_true(duke.global_position.distance_to(start) > 0.12)
	for sample: int in 15:
		for actor: AuctionRival in preview._rivals.values():
			var local: Vector3 = bay.to_local(actor.global_position)
			var back: float = bay.door_front() + float(preview._timing["door_sequence"]["peek_strip_depth"])
			assert_true(local.x < -0.07 or local.x > 3.07 or local.z > back + 0.30)
		await tree.create_timer(0.1).timeout
	assert_false(duke._walking)
	assert_true(duke.global_position.distance_to(start) > 0.8)
	for actor: AuctionRival in preview._rivals.values():
		var mark: Vector3 = bay.to_local(actor.global_position)
		assert_true(mark.x > 0.24 and mark.x < 2.76)
		var look: Vector3 = bay.global_basis.inverse() * actor.global_basis.x
		var opening_x: float = mark.x + look.x * (bay.door_front() - mark.z) / look.z
		assert_true(opening_x > 0.30 and opening_x < 2.70)

	preview._finish_peek()
	await tree.create_timer(1.72).timeout
	assert_true(duke.global_position.is_equal_approx(start))
	assert_true(preview._auction.active)

	duke.face_direction(Vector3.RIGHT)
	duke.first_step = 1
	duke.begin_walk(duke.global_position + Vector3.RIGHT * 3.0)
	assert_eq(duke._steps, 8)
	duke.begin_walk(duke.global_position + Vector3.RIGHT * 1.5)
	var support: int = duke.bone("LeftFoot")
	duke.advance_walk(0.04)
	var planted: Vector3 = rig.to_global(rig.get_bone_global_pose(support).origin)
	duke.advance_walk(0.13)
	assert_true(planted.distance_to(rig.to_global(rig.get_bone_global_pose(support).origin)) < 0.02)
	preview.free()
	RunState.phase = previous_phase
	RunState.cash = previous_cash
	Rng.start_run(previous_seed)


func test_cast_holds_props_against_the_palms() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var previous_phase: RunState.Phase = RunState.phase
	var previous_seed: String = RunState.seed_code
	var previous_cash: int = RunState.cash
	var preview: FacilityGravelHill = _add_preview(tree)
	preview.set_physics_process(false)
	await tree.process_frame
	for actor: AuctionRival in preview._rivals.values():
		var rig: Skeleton3D = actor.skeleton
		var wrist: int = actor.bone("RightHand")
		var fingertip: int = actor.bone("RightHandIndex4")
		var open: Vector3 = rig.get_bone_global_rest(wrist).affine_inverse() * rig.get_bone_global_rest(fingertip).origin
		var closed: Vector3 = rig.get_bone_global_pose(wrist).affine_inverse() * rig.get_bone_global_pose(fingertip).origin
		assert_true(closed.z > open.z)
		var paddle: Node3D = actor.find_child("Paddle", true, false) as Node3D
		assert_true((paddle.transform * Vector3(0, 0.053 / 0.72, 0)).z > 0.0)
		assert_eq(paddle.scene_file_path, "res://src/auction/bid_paddle.tscn")

	var door: DoorSequence = preview._door
	var board: Node3D = door._clipboard
	assert_true(board.visible)
	assert_true(board.global_basis.z.dot(Vector3.UP) > 0.8)
	assert_true(door.actor().to_local(board.global_position).x > 0.24)
	var skeleton: Skeleton3D = door._actor.skeleton
	var wrist: int = door._actor.bone("LeftHand")
	var board_from_wrist: Transform3D = board.transform.affine_inverse()
	var wrist_from_rig: Transform3D = skeleton.get_bone_global_pose(wrist).affine_inverse()
	var board_mesh: MeshInstance3D = board.get_node("Board") as MeshInstance3D
	var underside: float = -(board_mesh.mesh as BoxMesh).size.z * 0.5
	for finger: String in AuctionHandGrip.FINGERS:
		for joint: int in range(2, 5):
			var index: int = door._actor.bone("LeftHand" + finger + str(joint))
			var center: Vector3 = wrist_from_rig * skeleton.get_bone_global_pose(index).origin
			assert_true((board_from_wrist * center).z < underside - 0.004)
	door.begin(preview._timing["door_sequence"])
	assert_false(board.visible)
	assert_false(door._actor.left_arm_overridden)
	preview.free()
	RunState.phase = previous_phase
	RunState.cash = previous_cash
	Rng.start_run(previous_seed)


func test_player_and_rivals_share_a_paddle_with_the_number_covered() -> void:
	assert_eq(FirstPersonArms.BID_PADDLE, AuctionRival.PADDLE)
	var paddle: Node3D = AuctionRival.PADDLE.instantiate() as Node3D
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(paddle)
	var mesh: MeshInstance3D = paddle.find_child("SM_SSF_Paddle_A") as MeshInstance3D
	var material: StandardMaterial3D = mesh.material_override as StandardMaterial3D
	var original: StandardMaterial3D = mesh.mesh.surface_get_material(0) as StandardMaterial3D
	var atlas: Image = original.albedo_texture.get_image()
	if atlas.is_compressed():
		assert_eq(atlas.decompress(), OK)
	var recolored: Image = material.albedo_texture.get_image()
	var face: Color = atlas.get_pixelv(BidPaddle.CLEAN_FACE)
	var ink: Vector2i = Vector2i(216, 400)
	var rim: Vector2i = Vector2i(223, 391)
	var handle: Vector2i = Vector2i(437, 217)
	assert_ne(atlas.get_pixelv(ink), face)
	assert_eq(recolored.get_pixelv(ink), face)
	assert_eq(recolored.get_pixelv(rim), atlas.get_pixelv(rim))
	assert_eq(recolored.get_pixelv(handle), atlas.get_pixelv(handle))
	paddle.free()
