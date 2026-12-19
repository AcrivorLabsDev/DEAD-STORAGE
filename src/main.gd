class_name GamePresentation
extends Node
## Presents a fixed-resolution world behind the native-resolution interface.

const BRIGHTNESS: Shader = preload("res://src/render/shaders/brightness.gdshader")

var _brightness: ShaderMaterial
var _capture_in_progress: bool
var _title_camera: Camera3D
var _camera_origin: Vector3
var _drift_time: float
var _materializer: PsxMaterializer = PsxMaterializer.new()
var _world_pass: MeshInstance3D

@onready var _world_art: Node3D = %WorldArt
@onready var _container: SubViewportContainer = %GameViewport
@onready var _world_viewport: SubViewport = %WorldViewport
@onready var _ui_layer: CanvasLayer = %UILayer


func _ready() -> void:
	get_viewport().size_changed.connect(_resize_world)
	Settings.internal_resolution_changed.connect(_resize_world)
	_resize_world()
	tree_exiting.connect(Debug.presentation_exited.bind(self))
	_materializer.apply_to(_world_art)
	_world_pass = PsxLook.add_world_pass(_world_viewport)
	_brightness = ShaderMaterial.new()
	_brightness.shader = BRIGHTNESS
	_container.material = _brightness
	Settings.changed.connect(_apply_presentation_setting)
	_apply_presentation_setting("video", "brightness")
	_title_camera = _world_art.get_node_or_null("%TitleCamera") as Camera3D
	if _title_camera != null:
		_title_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		_camera_origin = _title_camera.position
	_attach_debug_ui()


func _attach_debug_ui() -> void:
	Debug.add_menu(_ui_layer, _world_viewport)


func _resize_world() -> void:
	var layout_size: Vector2 = get_viewport().get_visible_rect().size
	var resolution: Vector2 = Vector2(Settings.internal_resolution)
	if _capture_in_progress:
		resolution = Vector2(640, 360)
	elif Settings.internal_resolution == Settings.NATIVE:
		# Canvas stretch changes the layout size, while Native needs framebuffer pixels.
		resolution = Vector2(get_window().size)
	# A uniform scale keeps the fixed-size image undistorted on 16:10 windows.
	var fit: float = minf(layout_size.x / resolution.x, layout_size.y / resolution.y)
	PsxLook.snap_resolution = Vector2i(resolution)
	_container.size = resolution
	_container.scale = Vector2.ONE * fit
	_container.position = ((layout_size - resolution * fit) * 0.5).round()


func _process(delta: float) -> void:
	if _title_camera != null and _title_camera.is_current():
		_drift_time += delta
		_title_camera.position = _camera_origin + Vector3(sin(_drift_time * 0.16) * 0.22, 0.0, 0.0)


func _apply_presentation_setting(section: String, key: String) -> void:
	if section == "video" and key == "brightness":
		_brightness.set_shader_parameter(&"brightness", float(Settings.preference(section, key)) / 50.0)



func world_preview_texture() -> Texture2D:
	return _world_viewport.get_texture()


func set_clean_view(enabled: bool) -> void:
	_ui_layer.visible = not enabled
	for node: Node in get_tree().get_nodes_in_group(&"screenshot_arms"):
		if is_ancestor_of(node):
			(node as CanvasLayer).visible = not enabled


func capture_world_frame() -> Image:
	if _capture_in_progress:
		return null
	_capture_in_progress = true
	_resize_world()
	await RenderingServer.frame_post_draw
	var image: Image = _world_viewport.get_texture().get_image()
	_capture_in_progress = false
	_resize_world()
	return image
