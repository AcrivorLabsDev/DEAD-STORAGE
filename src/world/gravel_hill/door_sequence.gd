class_name DoorSequence
extends Node3D
## Choreographs the auctioneer, lock and curtain in one cancellable sequence.

signal opened

const AUCTIONEER: PackedScene = preload("res://assets/characters/rivals/elbolilloduro/auctioneer.glb")
const CUTTERS: PackedScene = preload("res://assets/props/tools/low_poly_psx_bolt_cutters.glb")
const OPEN_SOUND: StringName = &"sfx/facility/door_rollup_open"
const SLAM_SOUND: StringName = &"sfx/facility/door_rollup_slam"
const CLEAR_CURTAIN_STEP: Vector3 = Vector3(1.33, 0.0, 0.90)
const CLIPBOARD_CONTACT: Vector3 = Vector3(-0.108, -0.067, -0.007)
const CLIPBOARD_HOLD: Vector3 = Vector3(0.33, -0.29, -0.012)

var _tween: Tween
var _bay: GravelHillBay
var _player: StoragePlayer
var _actor: AuctionActorRig
var _cutters: Node3D
var _clipboard: Node3D
var _clipboard_arm: TwoBonePose
var _clipboard_wrist_basis: Basis
var _skeleton: Skeleton3D
var _arm_bones: Array[int] = []
var _arm_rest: Array[Quaternion] = []
var _timing: Dictionary
var _arrival: Tween
var _staged: bool


func _ready() -> void:
	_actor = AuctionActorRig.new()
	_actor.name = "Auctioneer"
	add_child(_actor)
	var source: Node3D = AuctionActorRig.MOTION_SOURCE.instantiate() as Node3D
	_actor.setup(AUCTIONEER, source)
	source.free()
	_skeleton = _actor.skeleton
	_cache_bones(["LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand"], _arm_bones, _arm_rest)
	_make_clipboard()
	_cutters = CUTTERS.instantiate() as Node3D
	_cutters.scale = Vector3.ONE * 0.15
	_cutters.rotation_degrees.y = -90.0
	add_child(_cutters)
	_cutters.hide()
	_actor.hide()


func stage(bay: GravelHillBay, player: StoragePlayer, speed: float) -> void:
	cancel()
	_bay = bay
	_player = player
	var spot: Vector3 = _cut_position() + Vector3(0.92, 0.0, 1.16)
	var offset: Vector3 = spot - _actor.global_position
	_actor.show()
	_set_clipboard(true)
	if _staged and offset.length() > 0.16 and offset.length() < 5.0:
		_actor.face_direction(offset)
		_actor.begin_walk(spot)
		_arrival = create_tween()
		_arrival.tween_method(_actor.advance_walk, 0.0, 1.0, offset.length() / speed)
		_arrival.tween_callback(_finish_arrival)
	else:
		_actor.global_position = spot
		_actor.reset_physics_interpolation()
		_finish_arrival()
	_staged = true


func _finish_arrival() -> void:
	_actor.stand()
	_face_auction_ring()


func begin(timing: Dictionary) -> void:
	_timing = timing
	if _arrival != null:
		_arrival.kill()
		_arrival = null
	_set_clipboard(false)
	var lock_point: Vector3 = _bay.lock_position()
	var stop: Vector3 = _cut_position()
	var start: Vector3 = _actor.global_position
	_actor.face_direction(stop - start)
	_actor.begin_walk(stop)
	_cutters.global_position = lock_point + Vector3(0.0, 0.015, 0.44)

	_tween = create_tween()
	_tween.tween_method(_actor.advance_walk, 0.0, 1.0, float(_timing["walk_seconds"]))
	_tween.tween_callback(_raise_cutters)
	_tween.tween_method(_squeeze.bind(lock_point), 0.0, 1.0, float(_timing["cut_seconds"]))
	_tween.tween_callback(_release_lock)
	var drop: PropertyTweener = _tween.tween_property(_bay.lock, "global_position:y", 0.082, float(_timing["drop_seconds"]))
	drop.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.parallel().tween_property(_bay.lock, "rotation_degrees:z", -67.0, float(_timing["drop_seconds"]))
	_tween.tween_callback(_begin_roll)
	_bay.roll_up(_tween, float(_timing["open_seconds"]))
	_tween.parallel().tween_method(_actor.advance_walk, 0.0, 1.0, float(_timing["open_seconds"]))
	_tween.tween_callback(_complete_roll)


func cancel() -> void:
	_set_clipboard(false)
	if _arrival != null:
		_arrival.kill()
		_arrival = null
	_actor.hands_overridden = false
	_actor.stand()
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


func actor() -> Node3D:
	return _actor


func face_auction() -> void:
	_face_auction_ring()


func _complete_roll() -> void:
	_set_clipboard(true)
	_actor.stand()
	_actor.face_direction(_bay.to_global(Vector3(0.95, 0.0, -1.25)) - _actor.global_position)
	opened.emit()


func _face_auction_ring() -> void:
	_actor.face_direction(_bay.to_global(Vector3(1.5, 0.0, 4.0)) - _actor.global_position)


func _make_clipboard() -> void:
	var mount: BoneAttachment3D = BoneAttachment3D.new()
	mount.bone_idx = _arm_bones[2]
	_skeleton.add_child(mount)
	_clipboard = Node3D.new()
	_clipboard.name = "Clipboard"
	mount.add_child(_clipboard)
	_clipboard_arm = TwoBonePose.new(_skeleton, _arm_bones[0], _arm_bones[1], _arm_bones[2])
	var hand: AuctionHandGrip = AuctionHandGrip.new(_skeleton, _arm_bones[2], -1.0)
	var span: Vector3 = Vector3.BACK
	var length: Vector3 = Vector3(1.0, 0.12, 0.0).normalized()
	var paper_normal: Vector3 = span.cross(length)
	var board_basis: Basis = Basis(span, length, paper_normal)
	# Match the slope of the open fingers while keeping the paper face up.
	_clipboard.basis = Basis(Vector3.RIGHT, 0.25) * Basis(Vector3.UP, Vector3.LEFT, Vector3.BACK)
	_clipboard_wrist_basis = board_basis * _clipboard.basis.inverse()
	_clipboard.position = hand.support_point(_clipboard.basis.z) - _clipboard.basis * CLIPBOARD_CONTACT
	_board_layer("Board", Vector3(0.22, 0.30, 0.014), Vector3.ZERO, Color("#60472d"))
	_board_layer("Paper", Vector3(0.187, 0.263, 0.003), Vector3(0.0, 0.0, 0.01), Color("#c7b994"))
	_board_layer("Clip", Vector3(0.086, 0.031, 0.018), Vector3(0.0, 0.132, 0.012), Color("#464849"))


func _set_clipboard(shown: bool) -> void:
	_clipboard.visible = shown
	_actor.left_arm_overridden = shown
	if shown:
		_pose_clipboard()
	else:
		_skeleton.set_bone_pose_rotation(_arm_bones[2], _arm_rest[2])


func _process(_delta: float) -> void:
	if _clipboard.visible:
		_pose_clipboard()


func _pose_clipboard() -> void:
	var shoulder: Vector3 = _skeleton.get_bone_global_pose(_arm_bones[0]).origin
	_clipboard_arm.reach(shoulder + CLIPBOARD_HOLD, Vector3(0.0, -1.0, -0.30))
	_clipboard_arm.orient_end(_clipboard_wrist_basis)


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


func _cache_bones(suffixes: Array[String], bones: Array[int], rests: Array[Quaternion]) -> void:
	for suffix: String in suffixes:
		for index: int in _skeleton.get_bone_count():
			if _skeleton.get_bone_name(index).ends_with(suffix):
				bones.append(index)
				rests.append(_skeleton.get_bone_pose_rotation(index))
				break


func _raise_cutters() -> void:
	_actor.stand()
	_actor.rotation.y = deg_to_rad(102.0)
	_actor.hands_overridden = true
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
	_actor.hands_overridden = false
	for index: int in _arm_bones.size():
		_skeleton.set_bone_pose_rotation(_arm_bones[index], _arm_rest[index])


func _begin_roll() -> void:
	Audio.play_cued(&"sfx/facility/padlock_drop", &"SUBTITLE_PADLOCK_DROP", _bay.lock)
	Audio.play_cued(OPEN_SOUND if Audio.has_sound(OPEN_SOUND) else SLAM_SOUND, &"SUBTITLE_ROLLUP", _bay.threshold, float(_timing["open_seconds"]))
	_actor.face_direction(CLEAR_CURTAIN_STEP)
	_actor.begin_walk(_actor.global_position + CLEAR_CURTAIN_STEP)
	_player.shake(0.016, float(_timing["open_seconds"]))
