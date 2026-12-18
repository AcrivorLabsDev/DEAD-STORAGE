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
	Vector3(29.542, 87.767, -3.082), Vector3(74.037, -164.693, 126.849),
	Vector3(-73.213, 98.217, 80.680), Vector3.ZERO,
]
const TOOL_GRIPS: Array[Vector3] = [
	Vector3(-0.008, 0.074, -0.040), Vector3(-0.012, 0.077, 0.038),
	Vector3(-0.006, 0.069, 0.005), Vector3(0.015, 0.065, 0.015),
]

# Orient the guard pose's curled fingers around either a forward or an upright grip.
const FLASHLIGHT_WRIST: Quaternion = Quaternion(0.148194, -0.303662, 0.035891, 0.9405)
const UPRIGHT_WRIST: Quaternion = Quaternion(-0.484609, 0.048984, -0.204927, 0.848976)
const FREE_ARM_OFFSET: Vector3 = Vector3(0.0, -3.0, 0.0)

var _animation: AnimationPlayer
var _skeleton: Skeleton3D
var _right_hand: int
var _left_shoulder: int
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
	_rig_origin = _rig.position
	var root: Node3D = %ArmsModel
	_animation = root.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	_skeleton = root.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_right_hand = _skeleton.find_bone("hand.R")
	_left_shoulder = _skeleton.find_bone("shoulder.L")
	if DisplayServer.get_name() == "headless":
		return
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
	var show_arms: bool = item != null or tool_owned
	_image.visible = show_arms and _tool_mount != null
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if _image.visible else SubViewport.UPDATE_DISABLED
	if not show_arms:
		return
	_apply_arm_pose(slot, item != null)
	if item == null and _tool_mount != null:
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


func _apply_arm_pose(slot: int, box_held: bool) -> void:
	var pose: StringName = &"knife_idle"
	var wrist: Quaternion = UPRIGHT_WRIST
	_camera.position = Vector3(0, 1.79, 0.26)
	_camera.near = 0.015
	if box_held:
		pose = &"relax"
		_camera.position = Vector3(0, 2.00, 0.57)
		_camera.near = 0.53
	elif slot <= 2:
		pose = &"guard_idle"
		_camera.position = Vector3(0, 1.87, 0.26)
		_camera.near = 0.31
		if slot == 0:
			wrist = FLASHLIGHT_WRIST

	# The importer can omit constant tracks, so clear the off-camera offset before sampling.
	_skeleton.set_bone_pose_position(_left_shoulder, _skeleton.get_bone_rest(_left_shoulder).origin)
	_animation.play(pose)
	_animation.seek(0.1, true)
	_animation.pause()
	if not box_held:
		var shoulder: Vector3 = _skeleton.get_bone_pose_position(_left_shoulder)
		_skeleton.set_bone_pose_position(_left_shoulder, shoulder + FREE_ARM_OFFSET)
		if pose == &"guard_idle":
			_skeleton.set_bone_pose_rotation(_right_hand, wrist.normalized())


func sway(delta: float, turn: Vector2, bob: float) -> void:
	if _tool_mount == null:
		return
	_idle_time += delta
	_rig.position = _rig_origin + Vector3(turn.x * 0.09, bob - turn.y * 0.09 + sin(_idle_time * 2.0) * 0.007, 0.0)


func _resize() -> void:
	_viewport.size = Vector2i(get_viewport().get_visible_rect().size)
