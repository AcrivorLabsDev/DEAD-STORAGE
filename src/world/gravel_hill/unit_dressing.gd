class_name UnitDressing
extends Node3D
## Places the seeded contents on the active bay's authored anchors.

const BOX_SIZES: Array[String] = ["small", "medium", "large"]
const BOX_WIDTHS: Array[float] = [0.41, 0.53, 0.65]


func populate(unit: UnitData, anchors: Node3D, rng: RandomNumberGenerator) -> void:
	var table: Dictionary = Data.table("unit_dressing")
	var normal_items: Dictionary = Data.table("items_normal")["items"]
	var sign_models: Dictionary = Data.table("signs")["models"]
	var box_props: Array[Node3D] = []
	for index: int in unit.boxes.size():
		var box: BoxData = unit.boxes[index]
		var size: int = clampi(box.normal_item_ids.size() + int(box.cursed_item_id != &"") - 1, 0, 2)
		var prop: Node3D = _place_model(table["boxes"][BOX_SIZES[size]], _anchor(anchors, "Box%d" % (index + 1)), BOX_WIDTHS[size])
		prop.rotation.y = rng.randf_range(-0.24, 0.24)
		_add_hitbox(prop)
		box_props.append(prop)

	var show_ids: Array[StringName] = choose_show_items(unit, rng, int(table["max_show_items"]))
	for index: int in show_ids.size():
		var anchor_position: Vector3
		var extent: float = 0.42
		if index < 2:
			anchor_position = _anchor(anchors, "Show%d" % (index + 1))
		else:
			# Display the last item on a side box to keep the aisle clear.
			var box_bounds: AABB = _bounds(box_props[1], Transform3D.IDENTITY)
			anchor_position = Vector3(box_props[1].position.x, box_bounds.end.y, box_props[1].position.z)
			extent = 0.33
		var show_item: Node3D = _place_model(normal_items[show_ids[index]]["asset_path"], anchor_position, extent, false)
		show_item.rotation.y = rng.randf_range(-0.45, 0.45)
		_add_hitbox(show_item)

	var furniture: Node3D = _place_model(table["furniture"][unit.archetype], _anchor(anchors, "Furniture"), 1.25, false)
	_add_hitbox(furniture)
	for id: StringName in unit.signs:
		match id:
			&"scratches":
				_place_model(sign_models[id], _anchor(anchors, "Scratches"), 0.46)
			&"upside_down_crucifix":
				var cross_prop: Node3D = _place_model(sign_models[id], _anchor(anchors, "Cross"), 0.42)
				cross_prop.rotation_degrees = Vector3(90, 0, 180)
			&"salt_line":
				_add_salt(_anchor(anchors, "Salt"), rng)
			&"breath_fog":
				_add_breath(_anchor(anchors, "Fog"), rng)
			&"child_drawing":
				# No licensed drawing is in the asset library yet.
				var drawing: MeshInstance3D = MeshInstance3D.new()
				var paper: QuadMesh = QuadMesh.new()
				paper.size = Vector2(0.20, 0.15)
				drawing.mesh = paper
				drawing.name = "PLACEHOLDER_ChildDrawing"
				box_props[0].add_child(drawing)
				var box: Node3D = box_props[0]
				var bounds: AABB = _bounds(box, box.transform.affine_inverse())
				drawing.position = Vector3(0.0, bounds.get_center().y, bounds.end.z + 0.012)


static func choose_show_items(unit: UnitData, rng: RandomNumberGenerator, limit: int) -> Array[StringName]:
	var candidates: Array[StringName] = []
	for box: BoxData in unit.boxes:
		for id: StringName in box.normal_item_ids:
			if id not in candidates:
				candidates.append(id)
	var result: Array[StringName] = []
	if candidates.is_empty():
		return result
	var count: int = rng.randi_range(1, mini(limit, candidates.size()))
	for index: int in count:
		var selected: int = rng.randi_range(0, candidates.size() - 1)
		result.append(candidates[selected])
		candidates.remove_at(selected)
	return result


func _anchor(anchors: Node3D, id: String) -> Vector3:
	return (anchors.get_node(id) as Marker3D).position


func _place_model(path: String, anchor_position: Vector3, extent: float, upscale: bool = true) -> Node3D:
	var prop: Node3D = Node3D.new()
	var model: Node3D = (load(path) as PackedScene).instantiate() as Node3D
	# Normalize imported collision so each solid prop uses one fitted box.
	for shape: Node in model.find_children("*", "CollisionShape3D", true, false):
		shape.free()
	for polygon: Node in model.find_children("*", "CollisionPolygon3D", true, false):
		polygon.free()
	var bounds: AABB = _bounds(model, Transform3D.IDENTITY)
	var factor: float = extent / maxf(0.001, bounds.get_longest_axis_size())
	if not upscale:
		factor = minf(1.0, factor)
	model.scale *= factor
	model.position = model.position * factor - Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z) * factor
	prop.add_child(model)
	add_child(prop)
	prop.position = anchor_position
	return prop


func _add_hitbox(prop: Node3D) -> void:
	var bounds: AABB = _bounds(prop, prop.transform.affine_inverse())
	var box: BoxShape3D = BoxShape3D.new()
	box.size = bounds.size.max(Vector3.ONE * 0.01)
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.shape = box
	shape.position = bounds.get_center()
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "Hitbox"
	body.add_child(shape)
	prop.add_child(body)


static func _bounds(node: Node3D, parent_transform: Transform3D) -> AABB:
	var pose: Transform3D = parent_transform * node.transform
	var mesh: MeshInstance3D = node as MeshInstance3D
	var bounds: AABB = pose * mesh.get_aabb() if mesh != null else AABB()
	for child: Node in node.get_children():
		if child is Node3D:
			var child_bounds: AABB = _bounds(child as Node3D, pose)
			if child_bounds.has_surface():
				bounds = bounds.merge(child_bounds) if bounds.has_surface() else child_bounds
	return bounds


func _add_salt(origin: Vector3, rng: RandomNumberGenerator) -> void:
	var grain: BoxMesh = BoxMesh.new()
	grain.size = Vector3(0.042, 0.009, 0.022)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color(0.79, 0.77, 0.69)
	grain.material = material
	var grains: MultiMesh = MultiMesh.new()
	grains.transform_format = MultiMesh.TRANSFORM_3D
	grains.mesh = grain
	grains.instance_count = 68
	for index: int in grains.instance_count:
		var offset: Vector3 = Vector3(index * 0.029 - 0.97, 0.0, rng.randf_range(-0.024, 0.024))
		grains.set_instance_transform(index, Transform3D(Basis(Vector3.UP, rng.randf() * TAU), offset))
	var salt: MultiMeshInstance3D = MultiMeshInstance3D.new()
	salt.name = "SaltLine"
	salt.position = origin
	salt.multimesh = grains
	salt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(salt)


func _add_breath(origin: Vector3, rng: RandomNumberGenerator) -> void:
	var particles: GPUParticles3D = GPUParticles3D.new()
	particles.name = "BreathFog"
	particles.position = origin
	particles.amount = 9
	particles.lifetime = 1.45
	particles.explosiveness = 0.84
	particles.use_fixed_seed = true
	particles.seed = rng.randi()
	var motion: ParticleProcessMaterial = ParticleProcessMaterial.new()
	motion.direction = Vector3(0, 0.45, 1)
	motion.spread = 27.0
	motion.initial_velocity_min = 0.07
	motion.initial_velocity_max = 0.25
	motion.gravity = Vector3(0, 0.06, 0)
	motion.scale_min = 0.4
	motion.scale_max = 1.5
	var opacity: Gradient = Gradient.new()
	opacity.offsets = PackedFloat32Array([0.0, 0.32, 1.0])
	opacity.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0)])
	var ramp: GradientTexture1D = GradientTexture1D.new()
	ramp.gradient = opacity
	motion.color_ramp = ramp
	particles.process_material = motion
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.42, 0.42)
	var softness: GradientTexture2D = GradientTexture2D.new()
	softness.fill = GradientTexture2D.FILL_RADIAL
	softness.fill_from = Vector2(0.5, 0.5)
	softness.fill_to = Vector2(1.0, 0.5)
	softness.gradient = Gradient.new()
	softness.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(0.61, 0.67, 0.73, 0.32)
	material.albedo_texture = softness
	quad.material = material
	particles.draw_pass_1 = quad
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(particles)
