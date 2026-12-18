extends GamePresentation
## Lets developers walk the shader test room and compare the same view with standard materials.

const CAVEAT: Font = preload("res://assets/fonts/caveat/Caveat-VariableFont_wght.ttf")
const WALK_SPEED: float = 2.8
const MOUSE_SENSITIVITY: float = 0.002
const STICK_SENSITIVITY: float = 1.8


@onready var _camera: Camera3D = _world_art.get_node("%Camera") as Camera3D
@onready var _flashlight: SpotLight3D = _world_art.get_node("%Flashlight") as SpotLight3D
@onready var _rule_tag: MeshInstance3D = _world_art.get_node("%RuleTag") as MeshInstance3D
@onready var _controls: PsxTestControls = %PsxControls


func _ready() -> void:
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_setup_rule_tag()
	super._ready()
	Settings.changed.connect(_apply_camera_setting)
	_apply_camera_setting("video", "fov")


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	PsxLook.intensity = Settings.preference("accessibility", "psx_intensity")
	PsxLook.reset_tuning()


func _attach_debug_ui() -> void:
	_controls.world_viewport = _world_viewport


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"debug_menu"):
		_controls.visible = not _controls.visible
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if _controls.visible else Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed(&"flashlight"):
		_flashlight.visible = not _flashlight.visible
	elif not _controls.visible and event.is_action_pressed(&"clipboard"):
		_rule_tag.visible = not _rule_tag.visible
	elif event.is_action_pressed(&"tool_1"):
		_controls.set_intensity(0)
	elif event.is_action_pressed(&"tool_2"):
		_controls.set_intensity(50)
	elif event.is_action_pressed(&"tool_3"):
		_controls.set_intensity(100)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var look: Vector2 = event.screen_relative * MOUSE_SENSITIVITY * float(Settings.preference("controls", "mouse_sensitivity"))
		if bool(Settings.preference("controls", "invert_mouse")):
			look.y *= -1
		_turn(look)
		return
	else:
		return
	get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if _controls.visible:
		return
	var look: Vector2 = Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down")
	if bool(Settings.preference("controls", "invert_controller")):
		look.y *= -1
	_turn(look * STICK_SENSITIVITY * delta * float(Settings.preference("controls", "controller_sensitivity")))
	var movement: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var heading: Basis = Basis(Vector3.UP, _camera.rotation.y)
	var next: Vector3 = _camera.position + heading * Vector3(movement.x, 0.0, movement.y) * WALK_SPEED * delta
	# This dev camera stays on the floor and inside the back and side walls.
	_camera.position = next.clamp(Vector3(-4.55, 1.7, -15.5), Vector3(4.55, 1.7, 3.55))


func _turn(amount: Vector2) -> void:
	_camera.rotation.y -= amount.x
	_camera.rotation.x = clampf(_camera.rotation.x - amount.y, -1.4, 1.4)


func _on_standard_materials_toggled(enabled: bool) -> void:
	_world_pass.visible = not enabled
	if enabled:
		_materializer.restore()
	else:
		_materializer.apply_to(_world_art)


func _on_back_pressed() -> void:
	SceneRouter.return_to_title()


func _setup_rule_tag() -> void:
	var page: SubViewport = SubViewport.new()
	page.size = Vector2i(800, 354)
	page.render_target_update_mode = SubViewport.UPDATE_ONCE
	_rule_tag.add_child(page)

	var paper: ColorRect = ColorRect.new()
	paper.size = Vector2(page.size)
	paper.color = Color("#e5d5ad")
	page.add_child(paper)

	var ink: Label = Label.new()
	var handwriting: FontVariation = FontVariation.new()
	handwriting.base_font = CAVEAT
	handwriting.variation_opentype = {0x77676874: 700}
	ink.size = paper.size
	ink.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ink.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ink.add_theme_font_override(&"font", handwriting)
	ink.add_theme_color_override(&"font_color", Color("#241913"))
	ink.add_theme_font_size_override(&"font_size", 132)
	ink.text = tr("DEBUG_PSX_TAG_LINE_1") + "\n" + tr("DEBUG_PSX_TAG_LINE_2")
	paper.add_child(ink)

	var surface: StandardMaterial3D = StandardMaterial3D.new()
	surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	surface.albedo_texture = page.get_texture()
	_rule_tag.material_override = surface
	_rule_tag.show()


func _apply_camera_setting(section: String, key: String) -> void:
	if section == "video" and key == "fov":
		_camera.fov = float(Settings.preference(section, key))
	elif section == "accessibility" and key == "psx_intensity":
		_controls.refresh()
