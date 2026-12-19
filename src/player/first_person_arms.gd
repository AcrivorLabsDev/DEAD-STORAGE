class_name FirstPersonArms
extends CanvasLayer
## Composites the Drillimpact rig through a separate camera so world geometry cannot cut through it.

const BID_PADDLE: PackedScene = preload("res://assets/environment/storage_facility/simpleones/SM_SSF_Paddle_A.glb")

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

# The scanner handle is wider than the guard pose's grip. Fit only the four fingers around it.
const SCANNER_FINGER_ROTATIONS: Dictionary[StringName, Quaternion] = {
	&"f_index.01.R": Quaternion(0.866456, 0.083492, -0.046498, 0.490021),
	&"f_index.02.R": Quaternion(0.480216, 0.020496, -0.018537, 0.876715),
	&"f_index.03.R": Quaternion(0.516699, -0.006125, 0.016195, 0.855992),
	&"f_middle.01.R": Quaternion(0.885139, 0.021878, -0.005078, 0.464784),
	&"f_middle.02.R": Quaternion(0.444870, 0.016411, -0.005259, 0.895429),
	&"f_middle.03.R": Quaternion(0.501650, -0.009590, 0.025533, 0.864641),
	&"f_ring.01.R": Quaternion(-0.015409, -0.473422, 0.879861, -0.038462),
	&"f_ring.02.R": Quaternion(0.417381, -0.013535, 0.016894, 0.908474),
	&"f_ring.03.R": Quaternion(0.439093, 0.004608, 0.042996, 0.897400),
	&"f_pinky.01.R": Quaternion(0.845941, -0.101850, 0.084556, 0.516586),
	&"f_pinky.02.R": Quaternion(0.452514, -0.025593, 0.061296, 0.889280),
	&"f_pinky.03.R": Quaternion(0.329362, -0.042771, 0.048007, 0.942012),
}

var _animation: AnimationPlayer
var _skeleton: Skeleton3D
var _right_hand: int
var _left_shoulder: int
var _scanner_finger_rotations: Dictionary[int, Quaternion]
var _rig_origin: Vector3
var _idle_time: float
var _tools: Dictionary[int, Node3D]
var _shown_tool: Node3D
var _tool_mount: BoneAttachment3D
var paddle_equipped: bool
var _paddle: Node3D
var _raise: Tween
var _paddle_height: float
var _paddle_arm: TwoBonePose
var _paddle_hand_basis: Basis
var _pose_slot: int
var _pose_tool: StringName
var _pose_item: Carryable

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
	_paddle_arm = TwoBonePose.new(_skeleton, _skeleton.find_bone("upper_arm.R"), _skeleton.find_bone("forearm.R"), _right_hand)
	_left_shoulder = _skeleton.find_bone("shoulder.L")
	for bone_name: StringName in SCANNER_FINGER_ROTATIONS:
		_scanner_finger_rotations[_skeleton.find_bone(bone_name)] = SCANNER_FINGER_ROTATIONS[bone_name].normalized()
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


func set_pose(slot: int, tool: StringName, item: Carryable) -> void:
	_pose_slot = slot
	_pose_tool = tool
	_pose_item = item
	_refresh_pose()


func set_auction_paddle(equipped: bool) -> void:
	if paddle_equipped == equipped:
		return
	paddle_equipped = equipped
	if _raise != null:
		_raise.kill()
		_raise = null
	_paddle_height = 0.0
	_refresh_pose()


func raise_bid_paddle(seconds: float) -> void:
	if not paddle_equipped:
		return
	if _raise != null:
		_raise.kill()
	_raise = create_tween().set_trans(Tween.TRANS_SINE)
	_raise.tween_property(self, "_paddle_height", 1.0, seconds * 0.29)
	_raise.tween_interval(seconds * 0.33)
	_raise.tween_property(self, "_paddle_height", 0.0, seconds * 0.38)


func _refresh_pose() -> void:
	if _animation == null:
		return
	if _shown_tool != null:
		_shown_tool.hide()
		_shown_tool = null
	# The stethoscope is carried offscreen outside the workbench scan view.
	var holding_paddle: bool = paddle_equipped and _pose_item == null
	var show_arms: bool = holding_paddle or _pose_item != null or (not _pose_tool.is_empty() and _pose_tool != &"stethoscope")
	_image.visible = show_arms and _tool_mount != null
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if _image.visible else SubViewport.UPDATE_DISABLED
	if not show_arms:
		return
	if holding_paddle:
		_apply_arm_pose(1, false)
		_camera.near = 0.38
		if _tool_mount != null:
			_show_paddle()
		return
	_apply_arm_pose(_pose_slot, _pose_item != null)
	if _pose_item == null and _tool_mount != null:
		var slot: int = _pose_slot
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


func _show_paddle() -> void:
	if _paddle == null:
		_paddle = BID_PADDLE.instantiate() as Node3D
		_paddle.name = "BidPaddle"
		_tool_mount.add_child(_paddle)
		var hand: Basis = _skeleton.global_basis * _skeleton.get_bone_global_pose(_right_hand).basis
		_paddle_hand_basis = (_camera.global_basis.inverse() * hand).orthonormalized()
		var upright: Basis = _paddle_hand_basis.inverse() * Basis(Vector3.FORWARD, -0.15)
		_paddle.basis = upright.orthonormalized().scaled(Vector3.ONE * 0.74)
		_paddle.position = Vector3(-0.008, 0.071, -0.025) - upright.y * 0.05
		PsxMaterializer.new().apply_to(_paddle)
	_shown_tool = _paddle
	_paddle.show()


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
	for bone: int in _scanner_finger_rotations:
		_skeleton.reset_bone_pose(bone)
	_animation.play(pose)
	_animation.seek(0.1, true)
	_animation.pause()
	if not box_held:
		var shoulder: Vector3 = _skeleton.get_bone_pose_position(_left_shoulder)
		_skeleton.set_bone_pose_position(_left_shoulder, shoulder + FREE_ARM_OFFSET)
		if pose == &"guard_idle":
			_skeleton.set_bone_pose_rotation(_right_hand, wrist.normalized())
		if slot == 2:
			for bone: int in _scanner_finger_rotations:
				_skeleton.set_bone_pose_rotation(bone, _scanner_finger_rotations[bone])


func sway(delta: float, turn: Vector2, bob: float) -> void:
	if _tool_mount == null:
		return
	_idle_time += delta
	if _shown_tool == _paddle and _paddle != null:
		_pose_bid_arm(turn, bob)
		return
	_rig.position = _rig_origin + Vector3(turn.x * 0.09, bob - turn.y * 0.09 + sin(_idle_time * 2.0) * 0.007, 0.0)


func _pose_bid_arm(turn: Vector2, bob: float) -> void:
	# Keep the upper arm down and outside the image while the hand follows the
	# paddle. Moving the whole model up exposes the cut end of the viewmodel.
	_rig.position = _rig_origin + Vector3(0.105, -0.13, 0.074)
	var wrist: Vector3 = Vector3(0.43, -0.40, -0.58).lerp(Vector3(0.31, -0.14, -0.61), _paddle_height)
	wrist += Vector3(turn.x * 0.055, bob * 0.42 - turn.y * 0.055, 0.0)
	var camera_to_rig: Basis = _skeleton.global_basis.inverse() * _camera.global_basis
	var bend: Vector3 = camera_to_rig * Vector3(0.58, -1.0, 0.38)
	_paddle_arm.reach(_skeleton.to_local(_camera.to_global(wrist)), bend)
	var roll: Basis = Basis(Vector3.BACK, _paddle_height * 0.11)
	_paddle_arm.orient_end(camera_to_rig * roll * _paddle_hand_basis)


func _resize() -> void:
	_viewport.size = Vector2i(get_viewport().get_visible_rect().size)
