extends TestCase
## Exercises the production ray and player against real colliders and carry fixtures.

const PLAYER: PackedScene = preload("res://src/player/player.tscn")
const BOX: PackedScene = preload("res://src/world/test_box.tscn")
const SNAP: PackedScene = preload("res://src/world/test_snap_point.tscn")


func test_ray_selects_nearest_enabled_target_and_respects_occlusion() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var world: Node3D = Node3D.new()
	tree.root.add_child(world)
	var ray: PlayerInteractor = PlayerInteractor.new()
	ray.enabled = false
	ray.collide_with_areas = true
	ray.collision_mask = 5
	var actor: StaticBody3D = StaticBody3D.new()
	world.add_child(actor)
	actor.add_child(ray)
	ray.setup(actor, 2.0, 0.5)

	var far: Interactable = _add_sensor(world, Vector3(0, 0, -1.7))
	_add_sensor(world, Vector3(0, 0, 1))
	var near: Interactable = _add_sensor(world, Vector3(0, 0, -0.85))
	var wall: StaticBody3D = StaticBody3D.new()
	wall.position = Vector3(1, 0, -1.1)
	wall.add_child(_test_shape())
	world.add_child(wall)
	await tree.physics_frame
	await tree.physics_frame
	ray.update_focus()
	assert_eq(ray.target, near)
	near.enabled = false
	ray.update_focus()
	assert_eq(ray.target, far)
	wall.position.x = 0.0
	await tree.physics_frame
	await tree.physics_frame
	ray.update_focus()
	assert_eq(ray.target, null)
	wall.position.x = 1.0
	(far.get_parent() as Node3D).position.z = -2.4
	await tree.physics_frame
	await tree.physics_frame
	ray.update_focus()
	assert_eq(ray.target, null)
	world.free()


func test_hold_releases_or_retargets_without_firing() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var actor: StaticBody3D = StaticBody3D.new()
	var ray: PlayerInteractor = PlayerInteractor.new()
	actor.add_child(ray)
	tree.root.add_child(actor)
	ray.setup(actor, 2.0, 0.5)
	var first: Interactable = _add_sensor(actor, Vector3.ZERO)
	first.hold_seconds = 0.5
	var other: Interactable = _add_sensor(actor, Vector3.ZERO)
	other.hold_seconds = 0.5
	var hits: Array[Node] = []
	first.interacted.connect(func(who: Node) -> void: hits.append(who))
	other.interacted.connect(func(who: Node) -> void: hits.append(who))
	ray.set_focus(first)
	ray.advance(0.2, true, true)
	ray.advance(0.2, false, false)
	ray.advance(0.5, false, true)
	assert_true(hits.is_empty())
	ray.advance(0.2, true, true)
	ray.set_focus(other)
	ray.advance(0.5, false, true)
	assert_true(hits.is_empty())
	ray.advance(0.25, true, true)
	ray.advance(0.25, false, true)
	assert_eq(hits, [actor])
	actor.free()


func test_heavy_carry_prevents_sprint_and_second_pickup_until_released() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var world: Node3D = Node3D.new()
	tree.root.add_child(world)
	var player: StoragePlayer = PLAYER.instantiate() as StoragePlayer
	player.scene_allows_sprint = true
	world.add_child(player)
	player.set_physics_process(false)
	var light: Carryable = _add_box(world, Vector3(5, 0, 0))
	var heavy: Carryable = _add_box(world, Vector3(7, 0, 0))
	heavy.weight = Carryable.Weight.HEAVY
	var previous_phase: RunState.Phase = RunState.phase
	RunState.phase = RunState.Phase.EVENING
	Input.action_press(&"sprint")
	assert_almost_eq(player.move_speed(), 4.0)
	assert_true(player.take(heavy))
	assert_eq(player.carried, heavy)
	assert_false(player.take(light))
	assert_eq(heavy.body.collision_layer, 0)
	assert_almost_eq(player.move_speed(), 1.82)
	player._release_carry()
	assert_false(heavy.body.freeze)
	assert_eq(heavy.body.linear_velocity, Vector3.ZERO)
	assert_eq(heavy.body.collision_layer, 1)
	assert_true(player.take(light))
	assert_almost_eq(player.move_speed(), 4.0)
	Input.action_release(&"sprint")
	RunState.phase = previous_phase
	world.free()


func test_snap_is_occupied_until_the_box_is_picked_up() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var world: Node3D = Node3D.new()
	tree.root.add_child(world)
	var player: StoragePlayer = PLAYER.instantiate() as StoragePlayer
	world.add_child(player)
	player.set_physics_process(false)
	var box: Carryable = _add_box(world, Vector3(5, 0, 0))
	var second: Carryable = _add_box(world, Vector3(7, 0, 0))
	var area: Area3D = SNAP.instantiate() as Area3D
	area.position = Vector3(0, 1.4, -1.5)
	world.add_child(area)
	var snap: SnapPoint = Interactable.on_collider(area) as SnapPoint
	assert_true(player.take(box))
	assert_true(snap.can_interact(player))
	player.interactor.set_focus(snap)
	assert_true(snap.preview.visible)
	snap.activate(player)
	assert_true(box.body.freeze)
	assert_eq(box.body.global_position, area.global_position)
	assert_eq(player.carried, null)
	assert_false(snap.preview.visible)
	assert_true(player.take(second))
	assert_false(snap.can_interact(player))
	player._release_carry()
	assert_true(player.take(box))
	assert_true(snap.can_interact(player))
	world.free()


func _add_sensor(parent: Node, location: Vector3) -> Interactable:
	var area: Area3D = Area3D.new()
	area.collision_layer = 4
	area.position = location
	area.add_child(_test_shape())
	var component: Interactable = Interactable.new()
	component.prompt_key = &"HUD_LIGHT_SWITCH"
	area.add_child(component)
	parent.add_child(area)
	return component


func _test_shape() -> CollisionShape3D:
	var shape: CollisionShape3D = CollisionShape3D.new()
	var extents: BoxShape3D = BoxShape3D.new()
	extents.size = Vector3(0.3, 0.3, 0.25)
	shape.shape = extents
	return shape


func _add_box(world: Node3D, location: Vector3) -> Carryable:
	var box: RigidBody3D = BOX.instantiate() as RigidBody3D
	box.position = location
	box.freeze = true
	world.add_child(box)
	return Interactable.on_collider(box) as Carryable


func test_mouse_look_respects_live_invert_and_freeze() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var player: StoragePlayer = PLAYER.instantiate() as StoragePlayer
	tree.root.add_child(player)
	var prior_invert: bool = Settings.preference("controls", "invert_mouse")
	Settings.set_preference("controls", "invert_mouse", false)
	player.add_mouse_look(Vector2(60, 40))
	player._process(0.016)
	assert_true(player.camera.rotation.y < 0.0)
	assert_true(player.camera.rotation.x < 0.0)

	player.freeze_look(true)
	var frozen: Vector3 = player.camera.rotation
	player.add_mouse_look(Vector2(60, 40))
	player._process(0.016)
	assert_eq(player.camera.rotation, frozen)

	player.freeze_look(false)
	Settings.set_preference("controls", "invert_mouse", true)
	player.add_mouse_look(Vector2(0, 40))
	player._process(0.016)
	assert_true(player.camera.rotation.x > frozen.x)
	player.set_controls_blocked(true)
	var blocked: Vector3 = player.camera.rotation
	player.add_mouse_look(Vector2(60, 40))
	player._process(0.016)
	assert_eq(player.camera.rotation, blocked)
	Settings.set_preference("controls", "invert_mouse", prior_invert)
	player.queue_free()
	await tree.process_frame
	await tree.process_frame


func test_flashlight_is_stowed_and_cannot_toggle_while_carrying() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var world: Node3D = Node3D.new()
	tree.root.add_child(world)
	var player: StoragePlayer = PLAYER.instantiate() as StoragePlayer
	player.starts_with_flashlight_on = true
	world.add_child(player)
	var lamp: SpotLight3D = player.get_node("%Flashlight") as SpotLight3D
	var box: Carryable = _add_box(world, Vector3(0, 1, -1))
	assert_true(lamp.visible)
	assert_true(player.take(box))
	assert_false(lamp.visible)
	assert_false(player._toggle_flashlight())
	assert_false(lamp.visible)
	player._release_carry()
	assert_true(lamp.visible)
	assert_true(player._toggle_flashlight())
	assert_false(lamp.visible)
	assert_true(player.take(box))
	assert_false(player._toggle_flashlight())
	player._release_carry()
	assert_false(lamp.visible)
	world.queue_free()
	await tree.process_frame
	await tree.process_frame


func test_room_has_distinct_light_and_heavy_box_fixtures() -> void:
	var room: PackedScene = load("res://src/world/test_room_world.tscn") as PackedScene
	var world: Node3D = room.instantiate() as Node3D
	var light: Carryable = world.get_node("Box1/Carryable") as Carryable
	var heavy: Carryable = world.get_node("Box2/Carryable") as Carryable
	assert_eq(light.weight, Carryable.Weight.LIGHT)
	assert_eq(heavy.weight, Carryable.Weight.HEAVY)
	assert_ne(light.prompt_key, heavy.prompt_key)
	assert_true((heavy.shape.shape as BoxShape3D).size.x > (light.shape.shape as BoxShape3D).size.x)
	world.free()


func test_tool_grips_hide_the_free_arm_and_box_carry_restores_it() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var world: Node3D = Node3D.new()
	tree.root.add_child(world)
	var player: StoragePlayer = PLAYER.instantiate() as StoragePlayer
	world.add_child(player)
	var arms: FirstPersonArms = player.get_node("%FirstPersonArms") as FirstPersonArms
	var skeleton: Skeleton3D = arms._skeleton
	var left_shoulder: int = skeleton.find_bone("shoulder.L")
	for slot: int in [0, 1, 2, 1, 2]:
		player._select_tool(slot)
		assert_true(skeleton.get_bone_pose_position(left_shoulder).y < -2.0)
		assert_true(skeleton.get_bone_pose_position(left_shoulder).y > -3.5)

	var right_hand: int = skeleton.find_bone("hand.R")
	var scanner_rotation: Basis = Basis.from_euler(FirstPersonArms.TOOL_ROTATIONS[2] * (PI / 180.0))
	var scanner_up: Vector3 = skeleton.global_basis * skeleton.get_bone_global_pose(right_hand).basis * scanner_rotation.y
	assert_true(scanner_up.normalized().dot(Vector3.UP) > 0.999)

	var box: Carryable = _add_box(world, Vector3(0, 1, -1))
	assert_true(player.take(box))
	assert_true(skeleton.get_bone_pose_position(left_shoulder).y > 0.0)
	player._release_carry()
	assert_true(skeleton.get_bone_pose_position(left_shoulder).y < -2.0)
	world.free()


func test_stethoscope_has_equipped_feedback_through_carry_and_tool_switches() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var world: Node3D = Node3D.new()
	tree.root.add_child(world)
	var player: StoragePlayer = PLAYER.instantiate() as StoragePlayer
	world.add_child(player)
	var hud: InteractionHud = InteractionHud.new()
	world.add_child(hud)
	player.equipped_tool_changed.connect(hud.set_equipped_tool)

	player._select_tool(1)
	assert_true(hud._stethoscope.visible)
	var arms_viewport: SubViewport = player.get_node("%FirstPersonArms").get_node("%ArmsViewport") as SubViewport
	assert_eq(arms_viewport.render_target_update_mode, SubViewport.UPDATE_DISABLED)
	var box: Carryable = _add_box(world, Vector3(0, 1, -1))
	assert_true(player.take(box))
	assert_false(hud._stethoscope.visible)
	player._release_carry()
	assert_true(hud._stethoscope.visible)
	player._select_tool(3)
	assert_false(hud._stethoscope.visible)
	world.free()


func test_scanner_fingers_wrap_over_the_handle_without_reposing_the_thumb() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var player: StoragePlayer = PLAYER.instantiate() as StoragePlayer
	tree.root.add_child(player)
	var arms: FirstPersonArms = player.get_node("%FirstPersonArms") as FirstPersonArms
	var skeleton: Skeleton3D = arms._skeleton
	var ring_tip: int = skeleton.find_bone("f_ring.03.R")
	var flashlight_ring_tip: Quaternion = skeleton.get_bone_pose_rotation(ring_tip)
	var thumb: Array[Quaternion] = []
	var thumb_bones: Array[StringName] = [&"thumb.01.R", &"thumb.02.R", &"thumb.03.R"]
	for joint: StringName in thumb_bones:
		thumb.append(skeleton.get_bone_pose_rotation(skeleton.find_bone(joint)))

	player._select_tool(2)
	for index: int in thumb_bones.size():
		assert_true(thumb[index].is_equal_approx(skeleton.get_bone_pose_rotation(skeleton.find_bone(thumb_bones[index]))))
	var grip: Transform3D = Transform3D(Basis.from_euler(FirstPersonArms.TOOL_ROTATIONS[2] * (PI / 180.0)), FirstPersonArms.TOOL_GRIPS[2])
	var scanner: Transform3D = skeleton.get_bone_global_pose(skeleton.find_bone("hand.R")) * grip
	for finger: StringName in [&"f_index.03.R", &"f_middle.03.R", &"f_ring.03.R", &"f_pinky.03.R"]:
		var joint: Vector3 = skeleton.get_bone_global_pose(skeleton.find_bone(finger)).origin
		assert_true((scanner.affine_inverse() * joint).z < -0.01)

	player._select_tool(0)
	assert_true(flashlight_ring_tip.is_equal_approx(skeleton.get_bone_pose_rotation(ring_tip)))
	player.free()


func test_flashlight_binding_accepts_a_held_sprint_modifier() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var player: StoragePlayer = PLAYER.instantiate() as StoragePlayer
	tree.root.add_child(player)
	player.set_physics_process(false)
	var lamp: SpotLight3D = player.get_node("%Flashlight") as SpotLight3D
	var bound_key: InputEventKey = InputEventKey.new()
	bound_key.physical_keycode = KEY_F12
	InputMap.action_add_event(&"flashlight", bound_key)
	var pressed: InputEventKey = bound_key.duplicate() as InputEventKey
	pressed.shift_pressed = true
	pressed.pressed = true
	Input.parse_input_event(pressed)
	Input.flush_buffered_events()
	player._apply_action_presses()
	assert_true(lamp.visible)
	var released: InputEventKey = pressed.duplicate() as InputEventKey
	released.pressed = false
	Input.parse_input_event(released)
	Input.flush_buffered_events()
	InputMap.action_erase_event(&"flashlight", bound_key)
	player.free()


func test_tool_bindings_accept_a_held_sprint_modifier() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var player: StoragePlayer = PLAYER.instantiate() as StoragePlayer
	tree.root.add_child(player)
	player.set_physics_process(false)
	var slot_key: InputEventKey = InputEventKey.new()
	slot_key.physical_keycode = KEY_F12
	var wheel_forward: InputEventMouseButton = InputEventMouseButton.new()
	wheel_forward.button_index = MOUSE_BUTTON_WHEEL_RIGHT
	var wheel_back: InputEventMouseButton = InputEventMouseButton.new()
	wheel_back.button_index = MOUSE_BUTTON_WHEEL_LEFT

	var bindings: Dictionary[StringName, InputEventWithModifiers] = {
		&"tool_2": slot_key,
		&"tool_next": wheel_forward,
		&"tool_prev": wheel_back,
	}
	var expected_slots: Array[int] = [1, 2, 1]
	var index: int = 0
	for action: StringName in bindings:
		var binding: InputEventWithModifiers = bindings[action]
		InputMap.action_add_event(action, binding)
		var pressed: InputEventWithModifiers = binding.duplicate() as InputEventWithModifiers
		pressed.shift_pressed = true
		pressed.pressed = true
		Input.parse_input_event(pressed)
		Input.flush_buffered_events()
		player._apply_action_presses()
		assert_eq(player._tool_slot, expected_slots[index])
		var released: InputEventWithModifiers = pressed.duplicate() as InputEventWithModifiers
		released.pressed = false
		Input.parse_input_event(released)
		Input.flush_buffered_events()
		InputMap.action_erase_event(action, binding)
		index += 1
		await tree.process_frame
	player.free()
