class_name AuctionHandGrip
extends RefCounted
## Sets a Mixamo hand around a prop from the palm side of its rest pose.

const FINGERS: Array[String] = ["Index", "Middle", "Ring", "Pinky"]
const FLEXION: Array[float] = [0.46, 0.79, 0.40]

var palm: Vector3
var _rig: Skeleton3D
var _prefix: String
var _basis: Basis
var _wrist_inverse: Transform3D
var _thumb_side: float


func _init(rig: Skeleton3D, wrist: int, thumb_side: float) -> void:
	_rig = rig
	_prefix = String(rig.get_bone_name(wrist))
	var wrist_rest: Transform3D = rig.get_bone_global_rest(wrist)
	_basis = wrist_rest.basis.orthonormalized()
	_wrist_inverse = wrist_rest.affine_inverse()
	_thumb_side = thumb_side
	var finger: String = "Middle" if rig.find_bone(_prefix + "Middle1") >= 0 else "Index"
	var knuckle: Vector3 = rig.get_bone_rest(rig.find_bone(_prefix + finger + "1")).origin
	var segment: float = rig.get_bone_rest(rig.find_bone(_prefix + finger + "2")).origin.length()
	palm = Vector3(0.0, knuckle.y + segment * 0.32, knuckle.z + segment * 0.83)


func curl(strength: float) -> void:
	# These rigs already flex their fingertips toward wrist-local +Z at rest.
	# Continue that bend around the handle.
	for finger: String in FINGERS:
		for joint: int in FLEXION.size():
			var index: int = _rig.find_bone(_prefix + finger + str(joint + 1))
			if index >= 0:
				_pose(index, Vector3.RIGHT, FLEXION[joint] * strength)
	var thumb: int = _rig.find_bone(_prefix + "Thumb1")
	if thumb >= 0:
		_pose(thumb, Vector3(0.0, -0.86, 0.51) * _thumb_side, 0.36 * strength)


func support_point(normal: Vector3) -> Vector3:
	# Position the underside at the open fingers' surface, above their joint centers.
	var height: float = normal.dot(palm)
	for finger: String in FINGERS:
		for joint: int in range(2, 5):
			var index: int = _rig.find_bone(_prefix + finger + str(joint))
			if index >= 0:
				var point: Vector3 = _wrist_inverse * _rig.get_bone_global_rest(index).origin
				var padding: float = 0.006 if joint == 4 else 0.008
				height = maxf(height, normal.dot(point) + padding)
	return palm + normal * (height - normal.dot(palm))


func _pose(index: int, axis: Vector3, angle: float) -> void:
	var parent: Basis = _rig.get_bone_global_rest(_rig.get_bone_parent(index)).basis.orthonormalized()
	var bend: Quaternion = Quaternion((parent.inverse() * _basis * axis).normalized(), angle)
	var rest: Quaternion = _rig.get_bone_rest(index).basis.orthonormalized().get_rotation_quaternion()
	_rig.set_bone_pose_rotation(index, bend * rest)
