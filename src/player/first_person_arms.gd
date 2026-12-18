class_name FirstPersonArms
extends CanvasLayer
## Composites the Drillimpact rig through a separate camera so world geometry cannot cut through it.

const TOOL_MODELS: Array[PackedScene] = [
	preload("res://assets/props/tools/flashlight.glb"),
	preload("res://src/player/stethoscope_model.tscn"),
	preload("res://src/player/thermal_scanner_model.tscn"),
	preload("res://assets/props/tools/uv_flashlight.glb"),
]
const TOOL_SCALES: Array[float] = [0.85, 1.0, 1.0, 1.15]
const TOOL_ROTATIONS: Array[Vector3] = [
	Vector3(29.542, 87.767, -3.082), Vector3(85.335, 64.367, -30.361),
	Vector3(-73.466, 131.385, 132.049), Vector3.ZERO,
]
const TOOL_GRIPS: Array[Vector3] = [
	Vector3(-0.008, 0.074, -0.040), Vector3(-0.0195, 0.0949, 0.0122),
	Vector3(0.0074, 0.0816, 0.0219), Vector3(0.015, 0.065, 0.015),
]

# Fit the handle in the guard pose's curled fingers with the lens facing forward.
const FLASHLIGHT_WRIST: Quaternion = Quaternion(0.148194, -0.303662, 0.035891, 0.9405)

var _animation: AnimationPlayer
var _skeleton: Skeleton3D
var _rig_origin: Vector3
var _idle_time: float
var _tools: Dictionary[int, Node3D]
var _shown_tool: Node3D
var _tool_mount: BoneAttachment3D

@onready var _viewport: SubViewport = %ArmsViewport
@onready var _image: TextureRect = %ArmsImage
@onready var _rig: Node3D = %Rig
@onready var _camera: Camera3D = %ArmsCamera


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_rig_origin = _rig.position
	var root: Node3D = %ArmsModel
	_animation = root.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	_skeleton = root.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_tool_mount = BoneAttachment3D.new()
	_tool_mount.bone_name = "hand.R"
	_skeleton.add_child(_tool_mount)
	_image.texture = _viewport.get_texture()
	PsxMaterializer.new().apply_to(_rig)
	var world_viewport: Viewport = get_viewport()
	world_viewport.size_changed.connect(_resize)
	_resize()


func set_pose(slot: int, item: Carryable) -> void:
	if _animation == null:
		return
	if _shown_tool != null:
		_shown_tool.hide()
		_shown_tool = null
	var tool_owned: bool = slot == 0 or StoragePlayer.TOOL_IDS[slot] in RunState.owned_tools
	_image.visible = item != null or tool_owned
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if _image.visible else SubViewport.UPDATE_DISABLED
	if not _image.visible:
		return
	var using_flashlight: bool = item == null and slot == 0
	var pose: StringName = &"knife_idle"
	_camera.position = Vector3(0, 1.79, 0.26)
	_camera.near = 0.015
	if item != null:
		pose = &"relax"
		_camera.position = Vector3(0, 2.00, 0.57)
		_camera.near = 0.53
	elif using_flashlight:
		pose = &"guard_idle"
		_camera.position = Vector3(0, 1.87, 0.26)
		_camera.near = 0.31
	elif slot == 2:
		# Carry the scanner at rest below the aiming line.
		_camera.position.y = 1.835
	_animation.play(pose)
	_animation.seek(0.1, true)
	_animation.pause()
	if using_flashlight:
		_skeleton.set_bone_pose_rotation(_tool_mount.bone_idx, FLASHLIGHT_WRIST.normalized())
	if item == null:
		_shown_tool = _tools.get(slot)
		if _shown_tool == null:
			_shown_tool = TOOL_MODELS[slot].instantiate() as Node3D
			_tool_mount.add_child(_shown_tool)
			_shown_tool.scale = Vector3.ONE * TOOL_SCALES[slot]
			_shown_tool.rotation_degrees = TOOL_ROTATIONS[slot]
			_shown_tool.position = TOOL_GRIPS[slot]
			PsxMaterializer.new().apply_to(_shown_tool)
			_tools[slot] = _shown_tool
		_shown_tool.show()


func sway(delta: float, turn: Vector2, bob: float) -> void:
	if _animation == null:
		return
	_idle_time += delta
	_rig.position = _rig_origin + Vector3(turn.x * 0.09, bob - turn.y * 0.09 + sin(_idle_time * 2.0) * 0.007, 0.0)


func _resize() -> void:
	_viewport.size = Vector2i(get_viewport().get_visible_rect().size)
