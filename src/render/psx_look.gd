extends Node
## Owns the shader globals shared by the world materials and the viewport pass.

const POST_SHADER: Shader = preload("res://src/render/shaders/psx_post.gdshader")
const STRENGTHS: Array[StringName] = [
	&"snap_strength", &"affine_strength", &"dither_strength", &"color_strength", &"fog_strength",
]

var intensity: int = 100:
	set(value):
		intensity = clampi(value, 0, 100)
		for key: StringName in STRENGTHS:
			set_strength(key, float(_defaults.get(key, 0.0)) * intensity / 100.0)

var fog_color: Color:
	set(value):
		fog_color = value
		var linear: Color = fog_color.srgb_to_linear()
		RenderingServer.global_shader_parameter_set(&"psx_fog_color", Vector4(linear.r, linear.g, linear.b, 1.0))

var fog_start: float:
	set(value):
		fog_start = maxf(0.0, value)
		RenderingServer.global_shader_parameter_set(&"psx_fog_start", fog_start)
		fog_end = fog_end

var fog_end: float:
	set(value):
		fog_end = maxf(fog_start + 0.01, value)
		RenderingServer.global_shader_parameter_set(&"psx_fog_end", fog_end)

var snap_resolution: Vector2i:
	set(value):
		snap_resolution = value.max(Vector2i.ONE)
		RenderingServer.global_shader_parameter_set(&"psx_snap_resolution", Vector2(snap_resolution))

var _defaults: Dictionary
var _strengths: Dictionary[StringName, float]


func _ready() -> void:
	reset_tuning()
	snap_resolution = Settings.DEFAULT_RESOLUTION
	Settings.changed.connect(_on_settings_changed)
	_on_settings_changed("accessibility", "psx_intensity")


func reset_tuning() -> void:
	_defaults = Data.table("psx_look")
	if _defaults.is_empty():
		return
	intensity = intensity
	fog_color = Color.html(_defaults["fog_color"])
	fog_start = float(_defaults["fog_start"])
	fog_end = fog_start + float(_defaults["fog_range"])


func set_strength(key: StringName, value: float) -> void:
	var strength: float = clampf(value, 0.0, 1.0)
	_strengths[key] = strength
	RenderingServer.global_shader_parameter_set(StringName("psx_" + key), strength)


func get_strength(key: StringName) -> float:
	return _strengths.get(key, 0.0)

func add_world_pass(world_viewport: SubViewport) -> MeshInstance3D:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = POST_SHADER
	material.render_priority = -10

	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	var pass_mesh: MeshInstance3D = MeshInstance3D.new()
	pass_mesh.name = &"PsxPost"
	pass_mesh.mesh = quad
	pass_mesh.material_override = material
	pass_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The shader positions the quad in clip space, beyond the CPU's view of its bounds.
	pass_mesh.extra_cull_margin = 16384.0
	world_viewport.add_child(pass_mesh)
	return pass_mesh


func _on_settings_changed(section: String, key: String) -> void:
	if section == "accessibility" and key == "psx_intensity":
		intensity = Settings.preference(section, key)
