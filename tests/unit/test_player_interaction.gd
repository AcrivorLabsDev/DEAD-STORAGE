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
