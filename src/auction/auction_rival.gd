class_name AuctionRival
extends Node3D
## Plays auction tells on the model's original Mixamo rig and carries its paddle.

const PADDLE: PackedScene = preload("res://assets/environment/storage_facility/simpleones/SM_SSF_Paddle_A.glb")
const IDLE_CLIP: StringName = &"Idle_FoldArms"
const IDLE_BONES: Dictionary[StringName, Array] = {
	&"Spine": [&"spine_01", "Spine"],
	&"Chest": [&"spine_02", "Spine1"],
	&"UpperChest": [&"spine_03", "Spine2"],
}
const HAND_BONES: Array[String] = ["RightArm", "RightForeArm", "RightHand"]
const LEGS: Array[String] = ["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"]

var _rig: Skeleton3D
var _model: Node3D
var _paddle: Node3D
var _gesture: Tween
var _motion: Tween
var _cooler: MeshInstance3D
var _sitting: bool
var _look: bool
var _point: bool
var _bones: Dictionary[String, int] = {}

@export var step_distance: float = 0.31
@export var step_seconds: float = 0.34


func setup(model: PackedScene, source: Node3D, cooler: bool) -> void:
	_model = model.instantiate() as Node3D
	add_child(_model)
	_rig = _model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var source_rig: Skeleton3D = source.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var source_player: AnimationPlayer = source.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	_play_retargeted_idle(source_rig, source_player.get_animation(IDLE_CLIP))
	var hand: BoneAttachment3D = BoneAttachment3D.new()
	hand.bone_idx = _bone("RightHand")
	_rig.add_child(hand)
	_paddle = PADDLE.instantiate() as Node3D
	# The long handle follows the palm rather than staying upright in world space.
	_paddle.scale = Vector3.ONE * 0.72
	_paddle.rotation_degrees.z = -86.0
	_paddle.position = Vector3(0.0, 0.065, -0.028)
	hand.add_child(_paddle)
	if cooler:
		_cooler = MeshInstance3D.new()
		_cooler.name = "PLACEHOLDER_Cooler"
		var box: BoxMesh = BoxMesh.new()
		box.size = Vector3(0.54, 0.43, 0.55)
		_cooler.mesh = box
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.albedo_color = Color(0.37, 0.40, 0.41)
		_cooler.material_override = material
		add_child(_cooler)
		_cooler.position = Vector3(-0.34, 0.215, 0.0)


func stage(spot: Vector3, attention: Vector3, spent: bool) -> void:
	_cancel_gesture()
	if _motion != null:
		_motion.kill()
	var toward: Vector3 = attention - spot
	var yaw: float = atan2(-toward.z, toward.x)
	if visible and global_position.distance_to(spot) < 5.0:
		_motion = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
		_motion.tween_property(self, "global_position", spot, 0.65)
		_motion.tween_property(self, "rotation:y", rotation.y + angle_difference(rotation.y, yaw), 0.65)
		_motion.tween_method(_walk_stride, 0.0, 1.0, 0.65)
		if spent:
			_motion.chain().tween_callback(tell.bind(&"sit"))
	else:
		global_position = spot
		rotation.y = yaw
		reset_physics_interpolation()
		if spent:
			_sitting = true
			_sit(1.0)
	show()


func tell(gesture: StringName) -> void:
	match gesture:
		&"look_around":
			_cancel_gesture()
			_look = true
			_gesture = create_tween()
			_gesture.tween_method(_look_around, 0.0, 1.0, 1.35)
		&"point":
			_cancel_gesture()
			_point = true
			_gesture = create_tween().set_trans(Tween.TRANS_SINE)
			_gesture.tween_method(_point_paddle, 0.0, 1.0, 0.16)
			_gesture.tween_interval(0.33)
			_gesture.tween_method(_point_paddle, 1.0, 0.0, 0.23)
		&"step_back":
			if _motion != null:
				_motion.kill()
			_motion = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			_motion.tween_property(self, "global_position", global_position - global_basis.x * step_distance, step_seconds)
			_motion.parallel().tween_method(_walk_stride, 0.0, 1.0, step_seconds)
		&"sit":
			_cancel_gesture()
			_sitting = true
			_gesture = create_tween().set_trans(Tween.TRANS_SINE)
			_gesture.tween_method(_sit, 0.0, 1.0, 0.55)


func _cancel_gesture() -> void:
	if _gesture != null:
		_gesture.kill()
	if _look:
		_look_around(0.0)
	if _point:
		_point_paddle(0.0)
	if _sitting:
		_sit(0.0)
	_look = false
	_point = false
	_sitting = false


func _look_around(weight: float) -> void:
	_aim("Head", Vector3.UP, sin(weight * TAU) * 0.61)


func _point_paddle(weight: float) -> void:
	_aim(HAND_BONES[0], Vector3.FORWARD, -1.68 * weight)
	_aim(HAND_BONES[1], Vector3.FORWARD, -0.36 * weight)
	_aim(HAND_BONES[2], Vector3.UP, 0.32 * weight)


func _walk_stride(weight: float) -> void:
	var stride: float = sin(weight * TAU)
	for index: int in LEGS.size():
		var side: float = 1.0 if index % 2 == 0 else -1.0
		var angle: float = 0.28 if index < 2 else -0.16
		_aim(LEGS[index], Vector3.BACK, stride * side * angle)


func _sit(weight: float) -> void:
	for index: int in LEGS.size():
		_aim(LEGS[index], Vector3.BACK, (1.34 if index < 2 else -1.26) * weight)
	var hips: int = _bone("Hips")
	var displacement: Vector3 = _actor_axis(Vector3(-0.23, -0.39, 0.0)) * weight
	_rig.set_bone_pose_position(hips, _rig.get_bone_rest(hips).origin + displacement)


func _aim(suffix: String, axis: Vector3, angle: float) -> void:
	var bone: int = _bone(suffix)
	var parent: int = _rig.get_bone_parent(bone)
	var axes: Basis = _rig.get_bone_global_rest(parent).basis.orthonormalized() if parent >= 0 else Basis.IDENTITY
	var rotation_delta: Quaternion = Quaternion((axes.inverse() * _actor_axis(axis)).normalized(), angle)
	_rig.set_bone_pose_rotation(bone, rotation_delta * _rig.get_bone_rest(bone).basis.get_rotation_quaternion())


func _actor_axis(axis: Vector3) -> Vector3:
	return (_rig.global_basis.inverse() * global_basis) * axis


func _bone(suffix: String) -> int:
	if not _bones.has(suffix):
		for index: int in _rig.get_bone_count():
			if _rig.get_bone_name(index).ends_with(suffix):
				_bones[suffix] = index
				break
	return _bones.get(suffix, -1)


func _play_retargeted_idle(source: Skeleton3D, clip: Animation) -> void:
	# The clip starts with folded arms. Retarget its breathing onto the torso and
	# retain the arms-down rest so the paddle and tells have a neutral starting pose.
	var source_map: BoneMap = BoneMap.new()
	source_map.profile = SkeletonProfileHumanoid.new()
	var target_map: BoneMap = BoneMap.new()
	target_map.profile = source_map.profile
	for profile_bone: StringName in IDLE_BONES:
		var names: Array = IDLE_BONES[profile_bone]
		source_map.set_skeleton_bone_name(profile_bone, names[0])
		target_map.set_skeleton_bone_name(profile_bone, _rig.get_bone_name(_bone(names[1])))

	var motion: Animation = Animation.new()
	motion.length = clip.length
	motion.loop_mode = Animation.LOOP_LINEAR
	for source_track: int in clip.get_track_count():
		if clip.track_get_type(source_track) != Animation.TYPE_ROTATION_3D:
			continue
		var source_name: StringName = clip.track_get_path(source_track).get_subname(0)
		var profile_name: StringName = source_map.find_profile_bone_name(source_name)
		if profile_name == &"":
			continue
		var target_name: StringName = target_map.get_skeleton_bone_name(profile_name)
		var from: int = source.find_bone(source_name)
		var to: int = _rig.find_bone(target_name)
		var source_parent: Basis = source.get_bone_global_rest(source.get_bone_parent(from)).basis.orthonormalized()
		var target_parent: Basis = _rig.get_bone_global_rest(_rig.get_bone_parent(to)).basis.orthonormalized()
		# Convert the source's parent-space rotation delta to the target's parent axes.
		var align: Quaternion = (target_parent.inverse() * source_parent).get_rotation_quaternion()
		var base: Quaternion = clip.track_get_key_value(source_track, 0)
		var rest: Quaternion = _rig.get_bone_rest(to).basis.get_rotation_quaternion()
		var target_track: int = motion.add_track(Animation.TYPE_ROTATION_3D)
		motion.track_set_path(target_track, NodePath("%s:%s" % [get_path_to(_rig), target_name]))
		for key: int in clip.track_get_key_count(source_track):
			var pose: Quaternion = clip.track_get_key_value(source_track, key)
			var target_pose: Quaternion = align * pose * base.inverse() * align.inverse() * rest
			motion.rotation_track_insert_key(target_track, clip.track_get_key_time(source_track, key), target_pose)

	var library: AnimationLibrary = AnimationLibrary.new()
	library.add_animation(&"idle", motion)
	var player: AnimationPlayer = AnimationPlayer.new()
	player.root_node = NodePath("..")
	add_child(player)
	player.add_animation_library(&"", library)
	player.play(&"idle")
