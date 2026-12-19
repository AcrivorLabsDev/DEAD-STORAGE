class_name AuctionActorRig
extends Node3D
## Retargets the cast's body motion while keeping each actor's arms free for props and gestures.

const MOTION_SOURCE: PackedScene = preload("res://assets/animations/quaternius_ual2/UAL2_Standard.glb")
const BODY_BONES: Dictionary[StringName, Array] = {
	&"Hips": ["pelvis", "Hips"],
	&"Spine": ["spine_01", "Spine"],
	&"Chest": ["spine_02", "Spine1"],
	&"UpperChest": ["spine_03", "Spine2"],
	&"LeftUpperLeg": ["thigh_l", "LeftUpLeg"],
	&"RightUpperLeg": ["thigh_r", "RightUpLeg"],
	&"LeftLowerLeg": ["calf_l", "LeftLeg"],
	&"RightLowerLeg": ["calf_r", "RightLeg"],
	&"LeftFoot": ["foot_l", "LeftFoot"],
	&"RightFoot": ["foot_r", "RightFoot"],
	&"LeftToes": ["ball_l", "LeftToeBase"],
	&"RightToes": ["ball_r", "RightToeBase"],
}
const UPPER_ARMS: Array[String] = ["LeftArm", "RightArm"]
const FOREARMS: Array[String] = ["LeftForeArm", "RightForeArm"]
const LEGS: Array[String] = ["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"]
const FADE_SECONDS: float = 0.16
const METRES_PER_CYCLE: float = 1.08

var skeleton: Skeleton3D
var paddle_raise: float
var head_turn: float
var hands_overridden: bool
var stride_phase: float

var _animation: AnimationPlayer
var _bones: Dictionary[String, int] = {}
var _relaxed_arms: Array[Quaternion] = []
var _walking: bool
var _walk_amount: float
var _idle_time: float


func setup(model: PackedScene, source: Node3D) -> void:
	var character: Node3D = model.instantiate() as Node3D
	add_child(character)
	skeleton = character.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	for side: int in UPPER_ARMS.size():
		var upper: int = bone(UPPER_ARMS[side])
		var elbow: int = bone(FOREARMS[side])
		var rest_arm: Vector3 = skeleton.get_bone_global_rest(elbow).origin - skeleton.get_bone_global_rest(upper).origin
		# The source characters are in a wide A-pose. Set the upper arm to hang
		# alongside the coat or shirt, leaving enough space for the hand and prop.
		var outward: float = 1.0 if side == 1 else -1.0
		var lower: float = atan2(rest_arm.z, -rest_arm.y) - outward * 0.14
		_relaxed_arms.append(_delta(upper, Vector3.RIGHT, lower) * _rest(upper))
	_make_library(source)
	stand()
	_update_arms(0.0)


func bone(suffix: String) -> int:
	if not _bones.has(suffix):
		for index: int in skeleton.get_bone_count():
			if skeleton.get_bone_name(index).ends_with("_" + suffix):
				_bones[suffix] = index
				break
	return _bones.get(suffix, -1)


func walk(speed: float, backwards: bool = false) -> void:
	var starting: bool = not _walking
	_walking = true
	var length: float = _animation.get_animation(&"walk").length
	var rate: float = length * speed / METRES_PER_CYCLE
	_animation.play(&"walk", FADE_SECONDS, -rate if backwards else rate, backwards)
	if starting and not backwards and stride_phase > 0.0:
		_animation.seek(stride_phase * length)


func stand() -> void:
	_walking = false
	_animation.play(&"idle", FADE_SECONDS)


func sit(weight: float) -> void:
	_walking = false
	_animation.pause()
	for index: int in LEGS.size():
		var joint: int = bone(LEGS[index])
		var angle: float = (1.34 if index < 2 else -1.26) * weight
		skeleton.set_bone_pose_rotation(joint, _delta(joint, Vector3.BACK, angle) * _rest(joint))
	var hips: int = bone("Hips")
	skeleton.set_bone_pose_position(hips, skeleton.get_bone_rest(hips).origin + Vector3(-0.23, -0.39, 0.0) * weight)


func face_direction(direction: Vector3) -> void:
	if Vector2(direction.x, direction.z).length_squared() > 0.0001:
		rotation.y = atan2(-direction.z, direction.x)


func _process(delta: float) -> void:
	_idle_time += delta
	if not hands_overridden:
		_update_arms(delta)
	var head: int = bone("Head")
	skeleton.set_bone_pose_rotation(head, _delta(head, Vector3.UP, head_turn) * _rest(head))


func _update_arms(delta: float) -> void:
	_walk_amount = move_toward(_walk_amount, float(_walking), delta / FADE_SECONDS)
	var swing: float = sin(_animation.current_animation_position * TAU / _animation.get_animation(&"walk").length) if _walking else 0.0
	for side: int in UPPER_ARMS.size():
		var upper: int = bone(UPPER_ARMS[side])
		var elbow: int = bone(FOREARMS[side])
		var swing_angle: float = swing * _walk_amount * (0.25 if side == 0 else -0.16)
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


func _make_library(source: Node3D) -> void:
	var source_rig: Skeleton3D = source.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var source_player: AnimationPlayer = source.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var source_map: BoneMap = BoneMap.new()
	source_map.profile = SkeletonProfileHumanoid.new()
	var target_map: BoneMap = BoneMap.new()
	target_map.profile = source_map.profile
	for profile_bone: StringName in BODY_BONES:
		var names: Array = BODY_BONES[profile_bone]
		source_map.set_skeleton_bone_name(profile_bone, names[0])
		target_map.set_skeleton_bone_name(profile_bone, skeleton.get_bone_name(bone(names[1])))

	var ball: Vector3 = source_rig.get_bone_global_rest(source_rig.find_bone("ball_l")).origin
	var foot: Vector3 = source_rig.get_bone_global_rest(source_rig.find_bone("foot_l")).origin
	var forward: Vector3 = ball - foot
	var facing: Basis = Basis(Vector3.UP, atan2(forward.z, forward.x))
	var library: AnimationLibrary = AnimationLibrary.new()
	library.add_animation(&"idle", _retarget(source_rig, source_player.get_animation(&"Idle_FoldArms"), source_map, target_map, facing, false))
	library.add_animation(&"walk", _retarget(source_rig, source_player.get_animation(&"Walk_Carry"), source_map, target_map, facing, true))
	_animation = AnimationPlayer.new()
	_animation.root_node = NodePath("..")
	add_child(_animation)
	_animation.add_animation_library(&"", library)


func _retarget(source: Skeleton3D, clip: Animation, source_map: BoneMap, target_map: BoneMap, facing: Basis, walking: bool) -> Animation:
	var motion: Animation = Animation.new()
	motion.length = clip.length
	motion.loop_mode = Animation.LOOP_LINEAR
	var upper_body: Array[StringName] = [&"Spine", &"Chest", &"UpperChest"]
	for profile: StringName in BODY_BONES:
		var from: int = source.find_bone(source_map.get_skeleton_bone_name(profile))
		var to: int = skeleton.find_bone(target_map.get_skeleton_bone_name(profile))
		var destination: NodePath = NodePath("%s:%s" % [get_path_to(skeleton), skeleton.get_bone_name(to)])
		var target_track: int = motion.add_track(Animation.TYPE_ROTATION_3D)
		motion.track_set_path(target_track, destination)
		var source_parent: Basis = source.get_bone_global_rest(source.get_bone_parent(from)).basis.orthonormalized()
		if profile == &"Hips":
			_add_hips_track(motion, clip, source.get_bone_name(from), destination, skeleton.get_bone_rest(to).origin, source_parent, walking)
		var track: int = _rotation_track(clip, source.get_bone_name(from))
		if track < 0 or (not walking and profile not in upper_body):
			motion.rotation_track_insert_key(target_track, 0.0, _rest(to))
			continue
		var target_parent: Basis = Basis.IDENTITY
		if skeleton.get_bone_parent(to) >= 0:
			target_parent = skeleton.get_bone_global_rest(skeleton.get_bone_parent(to)).basis.orthonormalized()
		var align: Quaternion = (target_parent.inverse() * facing * source_parent).get_rotation_quaternion()
		# Keep the torso movement of the carry clip and discard its carrying
		# posture. Shorter steps match the speed of the cast in the aisle.
		var torso: bool = profile == &"Hips" or profile in upper_body
		var base: Quaternion = source.get_bone_rest(from).basis.orthonormalized().get_rotation_quaternion()
		if torso:
			base = clip.track_get_key_value(track, 0)
		var gain: float = (0.42 if torso else 0.79) if walking else 1.0
		var inverse: Quaternion = base.inverse()
		var rest: Quaternion = _rest(to)
		if walking and profile == &"Hips":
			rest = Quaternion(Vector3.BACK, -0.045) * rest
		for key: int in clip.track_get_key_count(track):
			var pose: Quaternion = clip.track_get_key_value(track, key)
			var delta: Quaternion = (align * pose * inverse * align.inverse()).normalized()
			var target_pose: Quaternion = Quaternion.IDENTITY.slerp(delta, gain) * rest
			motion.rotation_track_insert_key(target_track, clip.track_get_key_time(track, key), target_pose.normalized())
	return motion


func _add_hips_track(motion: Animation, clip: Animation, source_name: StringName, destination: NodePath, rest: Vector3, source_parent: Basis, walking: bool) -> void:
	var target_track: int = motion.add_track(Animation.TYPE_POSITION_3D)
	motion.track_set_path(target_track, destination)
	if walking:
		for track: int in clip.get_track_count():
			if clip.track_get_type(track) != Animation.TYPE_POSITION_3D or clip.track_get_path(track).get_subname(0) != source_name:
				continue
			var first: Vector3 = clip.track_get_key_value(track, 0)
			for key: int in clip.track_get_key_count(track):
				var position: Vector3 = clip.track_get_key_value(track, key)
				var bob: float = clampf((source_parent * (position - first)).y, -0.022, 0.022)
				motion.position_track_insert_key(target_track, clip.track_get_key_time(track, key), rest + Vector3.UP * bob)
			return
	motion.position_track_insert_key(target_track, 0.0, rest)


func _rotation_track(clip: Animation, source_name: StringName) -> int:
	for track: int in clip.get_track_count():
		if clip.track_get_type(track) == Animation.TYPE_ROTATION_3D and clip.track_get_path(track).get_subname(0) == source_name:
			return track
	return -1
