class_name PsxMaterializer
extends RefCounted
## Applies reusable PSX material overrides without changing source meshes or materials.

const SPOT_LIT: Shader = preload("res://src/render/shaders/psx_spot_lit.gdshader")
const LIT: Shader = preload("res://src/render/shaders/psx_lit.gdshader")
const CUTOUT: Shader = preload("res://src/render/shaders/psx_cutout.gdshader")
const DOUBLE_SIDED: Shader = preload("res://src/render/shaders/psx_double_sided.gdshader")
const UNLIT: Shader = preload("res://src/render/shaders/psx_unlit.gdshader")
const READABLE: Shader = preload("res://src/render/shaders/psx_readable.gdshader")


class OriginalOverride:
	## Saves the instance state so the debug comparison can switch back in place.

	var mesh_instance: MeshInstance3D
	var material: Material
	var surface: int

	func _init(node: MeshInstance3D, previous: Material, surface_index: int = -1) -> void:
		mesh_instance = node
		material = previous
		surface = surface_index


var receive_spot_shadows: bool = false
var fog_distance_scale: float = 1.0

var _world_cache: Dictionary[BaseMaterial3D, ShaderMaterial]
var _readable_cache: Dictionary[BaseMaterial3D, ShaderMaterial]
var _originals: Array[OriginalOverride]


func apply_to(root: Node, readable: bool = false, snap_vertices: bool = true) -> void:
	readable = readable or root.is_in_group(&"psx_readable")
	snap_vertices = snap_vertices and not root.is_in_group(&"psx_unsnapped")
	var mesh_instance: MeshInstance3D = root as MeshInstance3D
	if mesh_instance != null:
		_apply_to_mesh(mesh_instance, readable)
		if not readable and not snap_vertices:
			mesh_instance.set_instance_shader_parameter(&"snap_scale", 0.0)
	for child: Node in root.get_children():
		apply_to(child, readable, snap_vertices)


func restore() -> void:
	for original: OriginalOverride in _originals:
		if not is_instance_valid(original.mesh_instance):
			continue
		if original.surface == -1:
			original.mesh_instance.material_override = original.material
		else:
			original.mesh_instance.set_surface_override_material(original.surface, original.material)
	_originals.clear()


func _apply_to_mesh(node: MeshInstance3D, readable: bool) -> void:
	if node.material_override != null:
		var source: BaseMaterial3D = node.material_override as BaseMaterial3D
		if source != null:
			_originals.append(OriginalOverride.new(node, source))
			node.material_override = _convert(source, readable)
		return

	for surface: int in node.get_surface_override_material_count():
		var source: BaseMaterial3D = node.get_active_material(surface) as BaseMaterial3D
		if source == null:
			continue
		_originals.append(OriginalOverride.new(node, node.get_surface_override_material(surface), surface))
		node.set_surface_override_material(surface, _convert(source, readable))


func _convert(source: BaseMaterial3D, readable: bool) -> ShaderMaterial:
	# A source shared by world props and readable surfaces needs a cached version for each pass.
	var cache: Dictionary[BaseMaterial3D, ShaderMaterial] = _readable_cache if readable else _world_cache
	if cache.has(source):
		return cache[source]

	var material: ShaderMaterial = ShaderMaterial.new()
	var cutout: bool = source.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
	var two_sided: bool = source.cull_mode == BaseMaterial3D.CULL_DISABLED
	material.shader = _pick_shader(source, readable, cutout, two_sided)
	if readable:
		material.render_priority = 10
	else:
		material.set_shader_parameter(&"fog_distance_scale", fog_distance_scale)
	if source.albedo_texture != null:
		material.set_shader_parameter(&"albedo_texture", source.albedo_texture)
	material.set_shader_parameter(&"albedo_color", source.albedo_color)
	material.set_shader_parameter(&"use_vertex_color", source.vertex_color_use_as_albedo)
	material.set_shader_parameter(&"vertex_color_srgb", source.vertex_color_is_srgb)
	material.set_shader_parameter(&"uv_scale", Vector2(source.uv1_scale.x, source.uv1_scale.y))
	material.set_shader_parameter(&"uv_offset", Vector2(source.uv1_offset.x, source.uv1_offset.y))
	if material.shader != LIT and material.shader != DOUBLE_SIDED and material.shader != SPOT_LIT:
		material.set_shader_parameter(&"two_sided", two_sided)
	if cutout:
		material.set_shader_parameter(&"alpha_cutoff", source.alpha_scissor_threshold)
	cache[source] = material
	return material


func _pick_shader(source: BaseMaterial3D, readable: bool, cutout: bool, two_sided: bool) -> Shader:
	if readable:
		return READABLE
	if source.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
		return UNLIT
	if cutout:
		return CUTOUT
	if two_sided:
		return DOUBLE_SIDED
	return SPOT_LIT if receive_spot_shadows else LIT
