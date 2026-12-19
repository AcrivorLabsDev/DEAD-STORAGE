class_name AuctionRival
extends AuctionActorRig
## Carries a paddle and walks between a bidder's station and the edge of the peek.

const PADDLE: PackedScene = preload("res://assets/environment/storage_facility/simpleones/SM_SSF_Paddle_A.glb")

@export var step_distance: float = 0.31
@export var step_seconds: float = 0.34

var _gesture: Tween
var _motion: Tween
var _cooler: MeshInstance3D
var _positioned: bool
var _seated: bool
var _walking_to_mark: bool
var _tell_on_arrival: StringName


func equip_paddle(cooler: bool) -> void:
	var wrist: int = bone("RightHand")
	var hand: BoneAttachment3D = BoneAttachment3D.new()
	hand.name = "PaddleGrip"
	hand.bone_idx = wrist
	skeleton.add_child(hand)
	var paddle: Node3D = PADDLE.instantiate() as Node3D
	paddle.name = "Paddle"
	var knuckle: Vector3 = skeleton.get_bone_rest(bone("RightHandIndex1")).origin
	var shaft: Vector3 = Vector3(1.0, 0.26, 0.0).normalized()
	var palm: Vector3 = Vector3(0.0, knuckle.y + 0.012, -0.022)
	paddle.scale = Vector3.ONE * 0.72
	paddle.rotation.z = -atan2(shaft.x, shaft.y)
	paddle.position = palm - shaft * 0.053
	hand.add_child(paddle)
	_curl_grip(wrist)
	if cooler:
		_cooler = MeshInstance3D.new()
		_cooler.name = "PLACEHOLDER_Cooler"
		_cooler.top_level = true
		var box: BoxMesh = BoxMesh.new()
		box.size = Vector3(0.54, 0.43, 0.55)
		_cooler.mesh = box
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.albedo_color = Color(0.37, 0.40, 0.41)
		_cooler.material_override = material
		add_child(_cooler)


func _curl_grip(wrist: int) -> void:
	var width_axis: Vector3 = skeleton.get_bone_global_rest(wrist).basis.x.normalized()
	var fingers: Array[String] = ["Index", "Middle", "Ring", "Pinky"]
	var bends: Array[float] = [-0.78, -1.02, -0.38]
	for finger: String in fingers:
		for joint: int in bends.size():
			var index: int = bone("RightHand%s%d" % [finger, joint + 1])
			if index < 0:
				continue
			var parent: Basis = skeleton.get_bone_global_rest(skeleton.get_bone_parent(index)).basis.orthonormalized()
			var curl: Quaternion = Quaternion((parent.inverse() * width_axis).normalized(), bends[joint])
			skeleton.set_bone_pose_rotation(index, curl * _rest(index))


func stage(spot: Vector3, attention: Vector3, speed: float, spent: bool) -> void:
	if _cooler != null:
		var forward: Vector3 = (attention - spot).slide(Vector3.UP).normalized()
		_cooler.global_position = spot - forward * 0.34 + Vector3.UP * 0.185
	move_to(spot, attention, speed, &"sit" if spent else &"")


func move_to(spot: Vector3, attention: Vector3, speed: float, arrival_tell: StringName = &"") -> void:
	_cancel_tell()
	_tell_on_arrival = arrival_tell
	if _motion != null:
		_motion.kill()
	var direction: Vector3 = spot - global_position
	var distance: float = direction.length()
	if not _positioned or distance > 5.0 or distance < 0.06:
		global_position = spot
		reset_physics_interpolation()
		_positioned = true
		show()
		_arrived(attention)
		return

	var seconds: float = distance / speed
	var heading: float = atan2(-direction.z, direction.x)
	var look: Vector3 = attention - spot
	var facing: float = atan2(-look.z, look.x)
	_walking_to_mark = true
	_motion = create_tween()
	_motion.tween_property(self, "rotation:y", rotation.y + angle_difference(rotation.y, heading), 0.14)
	_motion.tween_callback(begin_walk.bind(spot))
	_motion.tween_method(advance_walk, 0.0, 1.0, seconds)
	_motion.tween_property(self, "rotation:y", heading + angle_difference(heading, facing), 0.16).from(heading)
	_motion.tween_callback(_arrived.bind(attention))


func tell(gesture: StringName) -> void:
	match gesture:
		&"look_around":
			_cancel_tell()
			_gesture = create_tween().set_trans(Tween.TRANS_SINE)
			_gesture.tween_property(self, "head_turn", -0.52, 0.33)
			_gesture.tween_property(self, "head_turn", 0.38, 0.56)
			_gesture.tween_property(self, "head_turn", 0.0, 0.35)
		&"point":
			_cancel_tell()
			_gesture = create_tween().set_trans(Tween.TRANS_SINE)
			_gesture.tween_property(self, "paddle_raise", 1.0, 0.16)
			_gesture.tween_interval(0.33)
			_gesture.tween_property(self, "paddle_raise", 0.0, 0.23)
		&"step_back":
			if _walking_to_mark:
				_tell_on_arrival = gesture
				return
			if _motion != null:
				_motion.kill()
			begin_walk(global_position - global_basis.x * step_distance)
			_motion = create_tween()
			_motion.tween_method(advance_walk, 0.0, 1.0, step_seconds)
			_motion.tween_callback(stand)
		&"sit":
			if _walking_to_mark:
				_tell_on_arrival = gesture
				return
			_cancel_tell()
			_seated = true
			_gesture = create_tween().set_trans(Tween.TRANS_SINE)
			_gesture.tween_method(sit, 0.0, 1.0, 0.55)


func _arrived(attention: Vector3) -> void:
	_walking_to_mark = false
	face_direction(attention - global_position)
	stand()
	var arrival_tell: StringName = _tell_on_arrival
	_tell_on_arrival = &""
	tell(arrival_tell)


func _cancel_tell() -> void:
	if _gesture != null:
		_gesture.kill()
	head_turn = 0.0
	paddle_raise = 0.0
	if _seated:
		sit(0.0)
		stand()
		_seated = false
