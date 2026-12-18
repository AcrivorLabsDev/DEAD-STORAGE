extends TestCase
## Checks that the lot wires its player HUD, preview controls and placed obstacles.


func test_lot_preview_sprints_and_displays_the_equipped_stethoscope() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var previous_phase: RunState.Phase = RunState.phase
	var previous_seed: String = RunState.seed_code
	var previous_mode: Variant = Settings.preference("controls", "sprint_mode")
	Settings.set_preference("controls", "sprint_mode", "hold")
	var preview: FacilityGravelHill = _add_preview(tree)
	var player: StoragePlayer = preview.get_node("%WorldArt").get_node("%Player") as StoragePlayer
	preview._free_view(preview._arrival)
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
	await preview._door.opened
	assert_almost_eq(preview._clock.time_left, 15.0)
	assert_almost_eq(bay._curtain.scale.y, 0.025)
	assert_true(player._lamp.visible)

	Input.action_press(&"move_forward")
	await tree.create_timer(0.45).timeout
	Input.action_release(&"move_forward")
	assert_true(bay.to_local(player.global_position).z >= 0.46)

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
	await tree.create_timer(0.25).timeout
	assert_true(preview._clock.time_left < before)
	preview._input(key)
	assert_false(preview._lot_sheet.visible)
	preview._skip_peek()
	assert_true(preview._clock.is_stopped())
	assert_false(preview._timer_label.visible)
	assert_false(player._forced_flashlight)
	assert_almost_eq(bay._curtain.scale.y, 0.025)
	preview._next_unit()
	assert_eq(preview._index, 1)
	assert_almost_eq(bay._curtain.scale.y, 1.0)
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
