extends TestCase
## Checks shader selection, albedo inputs and instance-local material overrides.


func test_textured_standard_material_keeps_albedo_and_uvs() -> void:
	var source: StandardMaterial3D = StandardMaterial3D.new()
	var texture: Texture2D = GradientTexture2D.new()
	source.albedo_texture = texture
	source.albedo_color = Color(0.6, 0.4, 0.2)
	source.vertex_color_use_as_albedo = true
	source.vertex_color_is_srgb = true
	source.uv1_scale = Vector3(2.0, 3.0, 1.0)
	source.uv1_offset = Vector3(0.1, 0.2, 0.0)
	var instance: MeshInstance3D = _make_mesh(source)
	PsxMaterializer.new().apply_to(instance)
	var converted: ShaderMaterial = instance.get_surface_override_material(0) as ShaderMaterial
	assert_eq(converted.shader, PsxMaterializer.LIT)
	assert_eq(converted.get_shader_parameter(&"albedo_texture"), texture)
	assert_eq(converted.get_shader_parameter(&"albedo_color"), source.albedo_color)
	assert_eq(converted.get_shader_parameter(&"use_vertex_color"), true)
	assert_eq(converted.get_shader_parameter(&"vertex_color_srgb"), true)
	assert_eq(converted.get_shader_parameter(&"uv_scale"), Vector2(2.0, 3.0))
	assert_eq(converted.get_shader_parameter(&"uv_offset"), Vector2(0.1, 0.2))
	assert_eq(instance.mesh.surface_get_material(0), source)
	instance.free()


func test_alpha_and_alpha_scissor_select_cutout_with_authored_threshold() -> void:
	for transparency: int in [BaseMaterial3D.TRANSPARENCY_ALPHA, BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR]:
		var source: StandardMaterial3D = StandardMaterial3D.new()
		source.transparency = transparency
		source.cull_mode = BaseMaterial3D.CULL_DISABLED
		source.alpha_scissor_threshold = 0.3
		var instance: MeshInstance3D = _make_mesh(source)
		PsxMaterializer.new().apply_to(instance)
		var converted: ShaderMaterial = instance.get_surface_override_material(0) as ShaderMaterial
		assert_eq(converted.shader, PsxMaterializer.CUTOUT)
		assert_almost_eq(converted.get_shader_parameter(&"alpha_cutoff"), 0.3)
		assert_eq(converted.get_shader_parameter(&"two_sided"), true)
		instance.free()


func test_disabled_culling_selects_double_sided_for_orm() -> void:
	var source: ORMMaterial3D = ORMMaterial3D.new()
	source.cull_mode = BaseMaterial3D.CULL_DISABLED
	var instance: MeshInstance3D = _make_mesh(source)
	PsxMaterializer.new().apply_to(instance)
	var converted: ShaderMaterial = instance.get_surface_override_material(0) as ShaderMaterial
	assert_eq(converted.shader, PsxMaterializer.DOUBLE_SIDED)
	instance.free()


func test_unshaded_override_selects_unlit_and_can_be_restored() -> void:
	var original: StandardMaterial3D = StandardMaterial3D.new()
	original.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var instance: MeshInstance3D = _make_mesh(StandardMaterial3D.new())
	instance.material_override = original
	var materializer: PsxMaterializer = PsxMaterializer.new()
	materializer.apply_to(instance)
	var converted: ShaderMaterial = instance.material_override as ShaderMaterial
	assert_eq(converted.shader, PsxMaterializer.UNLIT)
	materializer.restore()
	assert_eq(instance.material_override, original)
	instance.free()


func test_shared_source_reuses_cache_with_readable_group_variant() -> void:
	var source: StandardMaterial3D = StandardMaterial3D.new()
	var root: Node3D = Node3D.new()
	var world_a: MeshInstance3D = _make_mesh(source)
	var world_b: MeshInstance3D = _make_mesh(source)
	var paper: MeshInstance3D = _make_mesh(source)
	paper.add_to_group(&"psx_readable")
	root.add_child(world_a)
	root.add_child(world_b)
	root.add_child(paper)
	var materializer: PsxMaterializer = PsxMaterializer.new()
	materializer.apply_to(root)
	var converted: ShaderMaterial = paper.get_surface_override_material(0) as ShaderMaterial
	assert_eq(converted.shader, PsxMaterializer.READABLE)
	assert_eq(world_a.get_active_material(0), world_b.get_active_material(0))
	assert_ne(world_a.get_active_material(0), paper.get_active_material(0))
	materializer.restore()
	assert_eq(paper.get_surface_override_material(0), null)
	assert_eq(paper.get_active_material(0), source)
	root.free()


func _make_mesh(source: BaseMaterial3D) -> MeshInstance3D:
	var mesh: QuadMesh = QuadMesh.new()
	mesh.material = source
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	return instance
