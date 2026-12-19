class_name AuctionActorRig
extends Node3D
## Gives the cast a relaxed idle, planted steps, and pose controls for handled props.

const MOTION_SOURCE: PackedScene = preload("res://assets/animations/quaternius_ual2/UAL2_Standard.glb")
const TORSO_BONES: Dictionary[StringName, Array] = {
	&"Spine": ["spine_01", "Spine"],
	&"Chest": ["spine_02", "Spine1"],
	&"UpperChest": ["spine_03", "Spine2"],
}
const ARMS: Array[String] = ["LeftArm", "RightArm"]
const ELBOWS: Array[String] = ["LeftForeArm", "RightForeArm"]
const THIGHS: Array[String] = ["LeftUpLeg", "RightUpLeg"]
const KNEES: Array[String] = ["LeftLeg", "RightLeg"]
const FEET: Array[String] = ["LeftFoot", "RightFoot"]

const STEP_HEIGHT: float = 0.065

var skeleton: Skeleton3D
var paddle_raise: float
var head_turn: float
var hands_overridden: bool
var left_arm_overridden: bool
var first_step: int

var _bones: Dictionary[String, int] = {}
var _relaxed_arms: Array[Quaternion] = []
var _legs: Array[TwoBonePose] = []
var _ankles: Array[Transform3D] = []
var _foot_marks: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _foot_targets: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _step_length: float
var _hip: int
var _hip_rest: Vector3
var _walking: bool
var _walk_start: Vector3
var _walk_end: Vector3
var _path_axis: Vector3
var _distance: float
var _steps: int
var _swing: float
var _idle_time: float


func setup(model: PackedScene, source: Node3D) -> void:
	var character: Node3D = model.instantiate() as Node3D
	add_child(character)
	skeleton = character.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_step_length = Data.table("auction")["presentation"]["cast_step_length"]
	_hip = bone("Hips")
	_hip_rest = skeleton.get_bone_rest(_hip).origin
	for side: int in 2:
		var upper: int = bone(ARMS[side])
		var elbow: int = bone(ELBOWS[side])
		var rest_arm: Vector3 = skeleton.get_bone_global_rest(elbow).origin - skeleton.get_bone_global_rest(upper).origin
		var outward: float = 1.0 if side == 1 else -1.0
		var lower: float = atan2(rest_arm.z, -rest_arm.y) - outward * 0.14
		_relaxed_arms.append(_delta(upper, Vector3.RIGHT, lower) * _rest(upper))
		var foot: int = bone(FEET[side])
		_legs.append(TwoBonePose.new(skeleton, bone(THIGHS[side]), bone(KNEES[side]), foot))
		_ankles.append(skeleton.get_bone_global_rest(foot))
	_play_idle(source)
	_update_arms()


func bone(suffix: String) -> int:
	if not _bones.has(suffix):
		var name_suffix: String = "_" + suffix
		_bones[suffix] = -1
		for index: int in skeleton.get_bone_count():
			if skeleton.get_bone_name(index).ends_with(name_suffix):
				_bones[suffix] = index
				break
	return _bones[suffix]


func begin_walk(destination: Vector3) -> void:
	_walk_start = global_position
	_walk_end = destination
	var path: Vector3 = (destination - _walk_start).slide(Vector3.UP)
	_distance = path.length()
	_path_axis = path.normalized()
	_steps = maxi(2, roundi(_distance / _step_length) + 1)
	for side: int in 2:
		_foot_marks[side] = skeleton.to_global(_ankles[side].origin)
	_walking = true


func advance_walk(weight: float) -> void:
	global_position = _walk_start.lerp(_walk_end, weight)
	var phase: float = weight * _steps
	var step: int = mini(floori(phase), _steps - 1)
	var step_time: float = phase - step
	var active: int = (step + first_step) % 2
	var swing: float = smoothstep(0.05, 0.96, step_time)
	var spacing: float = _distance / (_steps - 1)
	var edge: float = smoothstep(0.0, 0.65, minf(phase, _steps - phase))
	_swing = sin(phase * PI) * (-1.0 if first_step == 0 else 1.0) * edge
	skeleton.set_bone_pose_position(_hip, _hip_rest)
	var hip_drop: float = edge * (0.031 + 0.014 * sin(step_time * PI))
	for side: int in 2:
		var progress: float = minf(step * spacing, _distance)
		var lift: float = 0.0
		if side == active:
			var start: float = maxf(0.0, (step - 1) * spacing)
			progress = lerpf(start, minf(_distance, (step + 1) * spacing), swing)
			lift = sin(swing * PI) * minf(STEP_HEIGHT, spacing * 0.20)
		# During stance this mark is constant in world space, even as the actor travels.
		var ankle_y: float = global_position.y - _walk_start.y + lift
		var target: Vector3 = _foot_marks[side] + _path_axis * progress + Vector3.UP * ankle_y
		_foot_targets[side] = skeleton.to_local(target)
		var thigh: Vector3 = skeleton.get_bone_global_pose(bone(THIGHS[side])).origin
		var offset: Vector3 = thigh - _foot_targets[side]
		var reach: float = _legs[side].reach_length() - 0.001
		var vertical_reach: float = sqrt(maxf(0.0, reach * reach - offset.slide(Vector3.UP).length_squared()))
		# Lower the pelvis only as far as the longer stride needs to reach.
		hip_drop = maxf(hip_drop, offset.y - vertical_reach)
	skeleton.set_bone_pose_position(_hip, _hip_rest + Vector3.DOWN * hip_drop)
	for side: int in 2:
		_legs[side].reach(_foot_targets[side], Vector3.RIGHT)
		_legs[side].orient_end(_ankles[side].basis)


func stand() -> void:
	_walking = false
	_swing = 0.0
	skeleton.set_bone_pose_position(_hip, _hip_rest)
	for side: int in 2:
		skeleton.reset_bone_pose(bone(THIGHS[side]))
		skeleton.reset_bone_pose(bone(KNEES[side]))
		skeleton.reset_bone_pose(bone(FEET[side]))


func sit(weight: float) -> void:
	_walking = false
	_swing = 0.0
	for side: int in 2:
		var thigh: int = bone(THIGHS[side])
		var knee: int = bone(KNEES[side])
		skeleton.set_bone_pose_rotation(thigh, _delta(thigh, Vector3.BACK, 1.34 * weight) * _rest(thigh))
		skeleton.set_bone_pose_rotation(knee, _delta(knee, Vector3.BACK, -1.26 * weight) * _rest(knee))
	skeleton.set_bone_pose_position(_hip, _hip_rest + Vector3(-0.23, -0.39, 0.0) * weight)


func face_direction(direction: Vector3) -> void:
	if Vector2(direction.x, direction.z).length_squared() > 0.0001:
		rotation.y = atan2(-direction.z, direction.x)


func _process(delta: float) -> void:
	_idle_time += delta
	if not hands_overridden:
		_update_arms()
	var head: int = bone("Head")
	skeleton.set_bone_pose_rotation(head, _delta(head, Vector3.UP, head_turn) * _rest(head))


func _update_arms() -> void:
	for side: int in 2:
		if side == 0 and left_arm_overridden:
			continue
		var upper: int = bone(ARMS[side])
		var elbow: int = bone(ELBOWS[side])
		var swing_angle: float = _swing * (0.23 if side == 0 else -0.13)
		var lift: float = paddle_raise if side == 1 else 0.0
		swing_angle = lerpf(swing_angle, 1.48, lift) + sin(_idle_time * 2.3) * 0.025
		skeleton.set_bone_pose_rotation(upper, _delta(upper, Vector3.BACK, swing_angle) * _relaxed_arms[side])
		skeleton.set_bone_pose_rotation(elbow, _delta(elbow, Vector3.BACK, 0.20 + lift * 0.50) * _rest(elbow))


func _rest(index: int) -> Quaternion:
	return skeleton.get_bone_rest(index).basis.orthonormalized().get_rotation_quaternion()


func _delta(index: int, actor_axis: Vector3, angle: float) -> Quaternion:
	var parent: int = skeleton.get_bone_parent(index)
	var axes: Basis = skeleton.get_bone_global_rest(parent).basis.orthonormalized()
	return Quaternion((axes.inverse() * actor_axis).normalized(), angle)


func _play_idle(source: Node3D) -> void:
	var source_rig: Skeleton3D = source.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var source_player: AnimationPlayer = source.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var source_map: BoneMap = BoneMap.new()
	source_map.profile = SkeletonProfileHumanoid.new()
	var target_map: BoneMap = BoneMap.new()
	target_map.profile = source_map.profile
	for profile_bone: StringName in TORSO_BONES:
		var names: Array = TORSO_BONES[profile_bone]
		source_map.set_skeleton_bone_name(profile_bone, names[0])
		target_map.set_skeleton_bone_name(profile_bone, skeleton.get_bone_name(bone(names[1])))

	var ball: Vector3 = source_rig.get_bone_global_rest(source_rig.find_bone("ball_l")).origin
	var foot: Vector3 = source_rig.get_bone_global_rest(source_rig.find_bone("foot_l")).origin
	var forward: Vector3 = ball - foot
	var facing: Basis = Basis(Vector3.UP, atan2(forward.z, forward.x))
	var clip: Animation = source_player.get_animation(&"Idle_FoldArms")
	var idle: Animation = Animation.new()
	idle.length = clip.length
	idle.loop_mode = Animation.LOOP_LINEAR
	for track: int in clip.get_track_count():
		if clip.track_get_type(track) != Animation.TYPE_ROTATION_3D:
			continue
		var source_name: StringName = clip.track_get_path(track).get_subname(0)
		var profile: StringName = source_map.find_profile_bone_name(source_name)
		if profile == &"":
			continue
		var from: int = source_rig.find_bone(source_name)
		var target_name: StringName = target_map.get_skeleton_bone_name(profile)
		var to: int = skeleton.find_bone(target_name)
		var source_parent: Basis = source_rig.get_bone_global_rest(source_rig.get_bone_parent(from)).basis.orthonormalized()
		var target_parent: Basis = skeleton.get_bone_global_rest(skeleton.get_bone_parent(to)).basis.orthonormalized()
		var align: Quaternion = (target_parent.inverse() * facing * source_parent).get_rotation_quaternion()
		var base: Quaternion = clip.track_get_key_value(track, 0)
		var output: int = idle.add_track(Animation.TYPE_ROTATION_3D)
		idle.track_set_path(output, NodePath("%s:%s" % [get_path_to(skeleton), target_name]))
		for key: int in clip.track_get_key_count(track):
			var pose: Quaternion = clip.track_get_key_value(track, key)
			var rotation_delta: Quaternion = align * pose * base.inverse() * align.inverse() * _rest(to)
			idle.rotation_track_insert_key(output, clip.track_get_key_time(track, key), rotation_delta.normalized())
	var library: AnimationLibrary = AnimationLibrary.new()
	library.add_animation(&"idle", idle)
	var player: AnimationPlayer = AnimationPlayer.new()
	player.root_node = NodePath("..")
	add_child(player)
	player.add_animation_library(&"", library)
	player.play(&"idle")
