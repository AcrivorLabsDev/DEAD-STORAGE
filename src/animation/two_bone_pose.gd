class_name TwoBonePose
extends RefCounted
## Fits a skinned limb to a joint target and preserves its bone lengths.

var _rig: Skeleton3D
var _first: int
var _second: int
var _end: int
var _first_rest: Quaternion
var _second_rest: Quaternion
var _first_length: float
var _second_length: float


func _init(rig: Skeleton3D, first: int, second: int, end: int) -> void:
	_rig = rig
	_first = first
	_second = second
	_end = end
	_first_rest = rig.get_bone_rest(first).basis.orthonormalized().get_rotation_quaternion()
	_second_rest = rig.get_bone_rest(second).basis.orthonormalized().get_rotation_quaternion()
	_first_length = rig.get_bone_rest(second).origin.length()
	_second_length = rig.get_bone_rest(end).origin.length()


func reach_length() -> float:
	return _first_length + _second_length


func reach(target: Vector3, bend_toward: Vector3) -> void:
	_rig.set_bone_pose_rotation(_first, _first_rest)
	_rig.set_bone_pose_rotation(_second, _second_rest)
	var root: Vector3 = _rig.get_bone_global_pose(_first).origin
	var offset: Vector3 = target - root
	var direction: Vector3 = offset.normalized()
	var distance: float = clampf(offset.length(), absf(_first_length - _second_length) + 0.001, _first_length + _second_length - 0.001)
	var along: float = (_first_length ** 2 + distance ** 2 - _second_length ** 2) / (2.0 * distance)
	var bend: Vector3 = bend_toward.slide(direction).normalized()
	var joint: Vector3 = root + direction * along + bend * sqrt(maxf(0.0, _first_length ** 2 - along ** 2))
	_aim(_first, _second, joint)
	_aim(_second, _end, root + direction * distance)


func orient_end(basis: Basis) -> void:
	var parent: Basis = _rig.get_bone_global_pose(_second).basis
	_rig.set_bone_pose_rotation(_end, (parent.inverse() * basis).orthonormalized().get_rotation_quaternion())


func _aim(index: int, child: int, target: Vector3) -> void:
	var pose: Transform3D = _rig.get_bone_global_pose(index)
	var local: Basis = pose.basis.inverse()
	var current: Vector3 = (local * (_rig.get_bone_global_pose(child).origin - pose.origin)).normalized()
	var desired: Vector3 = (local * (target - pose.origin)).normalized()
	_rig.set_bone_pose_rotation(index, (_rig.get_bone_pose_rotation(index) * Quaternion(current, desired)).normalized())
