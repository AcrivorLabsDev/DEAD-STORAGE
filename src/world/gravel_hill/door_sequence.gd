class_name DoorSequence
extends Node3D
## Choreographs the auctioneer, lock and curtain in one cancellable sequence.

signal opened

const AUCTIONEER: PackedScene = preload("res://assets/characters/rivals/elbolilloduro/auctioneer.glb")
const CUTTERS: PackedScene = preload("res://assets/props/tools/low_poly_psx_bolt_cutters.glb")
const OPEN_SOUND: StringName = &"sfx/facility/door_rollup_open"
const SLAM_SOUND: StringName = &"sfx/facility/door_rollup_slam"

var _tween: Tween
var _bay: GravelHillBay
var _player: StoragePlayer
var _actor: Node3D
var _cutters: Node3D
var _clipboard: Node3D
var _skeleton: Skeleton3D
var _leg_bones: Array[int] = []
var _leg_rest: Array[Quaternion] = []
var _arm_bones: Array[int] = []
var _arm_rest: Array[Quaternion] = []
var _timing: Dictionary
var _facing_player: bool


func _ready() -> void:
	_actor = AUCTIONEER.instantiate() as Node3D
	add_child(_actor)
	_skeleton = _actor.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_cache_bones(["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"], _leg_bones, _leg_rest)
	_cache_bones(["LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand"], _arm_bones, _arm_rest)
	_make_clipboard()
	_cutters = CUTTERS.instantiate() as Node3D
	_cutters.scale = Vector3.ONE * 0.15
	_cutters.rotation_degrees.y = -90.0
	add_child(_cutters)
	_cutters.hide()
	_actor.hide()


func stage(bay: GravelHillBay, player: StoragePlayer) -> void:
	cancel()
	_bay = bay
	_player = player
	_actor.global_position = _cut_position() + Vector3(0.92, 0.0, 1.16)
	_actor.show()
	_clipboard.show()
	_facing_player = true
	_face_player(1.0)


func begin(timing: Dictionary) -> void:
	_timing = timing
	_facing_player = false
	_clipboard.hide()
	var lock_point: Vector3 = _bay.lock_position()
	var stop: Vector3 = _cut_position()
	var start: Vector3 = _actor.global_position
	_face_direction(stop - start)
	_cutters.global_position = lock_point + Vector3(0.0, 0.015, 0.44)

	_tween = create_tween()
	_tween.tween_method(_walk.bind(start, stop), 0.0, 1.0, float(_timing["walk_seconds"]))
	_tween.tween_callback(_raise_cutters)
	_tween.tween_method(_squeeze.bind(lock_point), 0.0, 1.0, float(_timing["cut_seconds"]))
	_tween.tween_callback(_release_lock)
	var drop: PropertyTweener = _tween.tween_property(_bay.lock, "global_position:y", 0.082, float(_timing["drop_seconds"]))
	drop.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.parallel().tween_property(_bay.lock, "rotation_degrees:z", -67.0, float(_timing["drop_seconds"]))
	_tween.tween_callback(_begin_roll)
	_bay.roll_up(_tween, float(_timing["open_seconds"]))
	_tween.parallel().tween_method(_walk.bind(stop, stop + Vector3(1.33, 0.0, 0.29)), 0.0, 1.0, float(_timing["open_seconds"]))
	_tween.tween_callback(_complete_roll)


func cancel() -> void:
	_facing_player = false
	if _tween != null:
		_tween.kill()
		_tween = null
	if is_instance_valid(_bay):
		_bay.close()
		_bay = null
	for index: int in _arm_bones.size():
		_skeleton.set_bone_pose_rotation(_arm_bones[index], _arm_rest[index])
	_actor.hide()
	_cutters.hide()


func _process(delta: float) -> void:
	if _facing_player:
		_face_player(1.0 - exp(-8.0 * delta))


func actor() -> Node3D:
	return _actor


func _complete_roll() -> void:
	_clipboard.show()
	_facing_player = true
	opened.emit()


func _make_clipboard() -> void:
	var mount: BoneAttachment3D = BoneAttachment3D.new()
	mount.bone_idx = _arm_bones[2]
	_skeleton.add_child(mount)
	_clipboard = Node3D.new()
	_clipboard.name = "Clipboard"
	mount.add_child(_clipboard)
	_clipboard.position = Vector3(0.0, 0.06, 0.095)
	_clipboard.rotation_degrees.x = -12.0
	_board_layer("Board", Vector3(0.22, 0.30, 0.014), Vector3.ZERO, Color("#60472d"))
	_board_layer("Paper", Vector3(0.187, 0.263, 0.003), Vector3(0.0, 0.0, 0.01), Color("#c7b994"))
	_board_layer("Clip", Vector3(0.086, 0.031, 0.018), Vector3(0.0, 0.132, 0.012), Color("#464849"))


func _board_layer(layer_name: String, size: Vector3, offset: Vector3, color: Color) -> void:
	var layer: MeshInstance3D = MeshInstance3D.new()
	layer.name = layer_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	layer.mesh = mesh
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	layer.material_override = material
	_clipboard.add_child(layer)
	layer.position = offset


func _cut_position() -> Vector3:
	var point: Vector3 = _bay.lock_position()
	return Vector3(point.x + 0.21, 0.04, point.z + 0.94)


func _face_direction(direction: Vector3) -> void:
	_actor.rotation.y = atan2(-direction.z, direction.x)


func _face_player(weight: float) -> void:
	var direction: Vector3 = _player.global_position - _actor.global_position
	if Vector2(direction.x, direction.z).length_squared() > 0.01:
		_actor.rotation.y = lerp_angle(_actor.rotation.y, atan2(-direction.z, direction.x), weight)


func _cache_bones(suffixes: Array[String], bones: Array[int], rests: Array[Quaternion]) -> void:
	for suffix: String in suffixes:
		for index: int in _skeleton.get_bone_count():
			if _skeleton.get_bone_name(index).ends_with(suffix):
				bones.append(index)
				rests.append(_skeleton.get_bone_pose_rotation(index))
				break


func _walk(weight: float, start: Vector3, stop: Vector3) -> void:
	var stride: float = sin(weight * TAU * 2.0)
	_actor.global_position = start.lerp(stop, weight) + Vector3.UP * absf(stride) * 0.034
	for index: int in _leg_bones.size():
		var angle: float = stride * (0.33 if index % 2 == 0 else -0.33)
		if index >= 2:
			angle = maxf(angle, 0.0)
		var bone: int = _leg_bones[index]
		var axis: Vector3 = (_skeleton.get_bone_global_rest(bone).basis.inverse() * Vector3.BACK).normalized()
		_skeleton.set_bone_pose_rotation(bone, _leg_rest[index] * Quaternion(axis, angle))


func _raise_cutters() -> void:
	_actor.rotation.y = deg_to_rad(102.0)
	_cutters.show()


func _squeeze(weight: float, lock_point: Vector3) -> void:
	var pinch: float = smoothstep(0.53, 1.0, weight)
	_cutters.position.z = to_local(lock_point).z + lerpf(0.46, 0.39, weight)
	_cutters.scale.z = lerpf(0.15, 0.10, pinch)
	if _arm_bones.size() == 6:
		_pose_arm(0, _cutters.to_global(Vector3(1.40, 0.0, 0.60)))
		_pose_arm(3, _cutters.to_global(Vector3(1.40, 0.0, -0.60)))


func _pose_arm(chain: int, grip: Vector3) -> void:
	var upper: int = _arm_bones[chain]
	var elbow: int = _arm_bones[chain + 1]
	var hand: int = _arm_bones[chain + 2]
	_skeleton.set_bone_pose_rotation(upper, _arm_rest[chain])
	_skeleton.set_bone_pose_rotation(elbow, _arm_rest[chain + 1])
	var shoulder: Vector3 = _skeleton.get_bone_global_pose(upper).origin
	var reach: Vector3 = _skeleton.to_local(grip) - shoulder
	var upper_length: float = _skeleton.get_bone_rest(elbow).origin.length()
	var fore_length: float = _skeleton.get_bone_rest(hand).origin.length()
	var length: float = clampf(reach.length(), absf(upper_length - fore_length) + 0.001, upper_length + fore_length - 0.001)
	var axis: Vector3 = reach.normalized()
	var along: float = (upper_length * upper_length + length * length - fore_length * fore_length) / (2.0 * length)
	var elbow_down: Vector3 = Vector3.DOWN.slide(axis).normalized()
	var elbow_target: Vector3 = shoulder + axis * along + elbow_down * sqrt(maxf(0.0, upper_length * upper_length - along * along))
	_aim_bone(upper, elbow, elbow_target)
	_aim_bone(elbow, hand, shoulder + axis * length)


func _aim_bone(bone: int, child: int, target: Vector3) -> void:
	var pose: Transform3D = _skeleton.get_bone_global_pose(bone)
	var inverse: Basis = pose.basis.inverse()
	var from_axis: Vector3 = (inverse * (_skeleton.get_bone_global_pose(child).origin - pose.origin)).normalized()
	var to_axis: Vector3 = (inverse * (target - pose.origin)).normalized()
	_skeleton.set_bone_pose_rotation(bone, _skeleton.get_bone_pose_rotation(bone) * Quaternion(from_axis, to_axis))


func _release_lock() -> void:
	Audio.play_cued(&"sfx/facility/bolt_cutters_cut", &"SUBTITLE_BOLT_CUT", _bay.lock)
	_cutters.hide()
	for index: int in _arm_bones.size():
		_skeleton.set_bone_pose_rotation(_arm_bones[index], _arm_rest[index])


func _begin_roll() -> void:
	Audio.play_cued(&"sfx/facility/padlock_drop", &"SUBTITLE_PADLOCK_DROP", _bay.lock)
	Audio.play_cued(OPEN_SOUND if Audio.has_sound(OPEN_SOUND) else SLAM_SOUND, &"SUBTITLE_ROLLUP", _bay.threshold, float(_timing["open_seconds"]))
	_face_direction(Vector3(1.33, 0.0, 0.29))
	_player.shake(0.016, float(_timing["open_seconds"]))
