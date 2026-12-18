class_name GravelHillBay
extends StaticBody3D
## Keeps the curtain, attached hardware and threshold collision in sync.

const PEEK_SIDE_INSET: float = 0.28

@onready var interior: Node3D = $Interior
@onready var threshold: Marker3D = $Threshold
@onready var lock: Node3D = $Padlock
@onready var _curtain: Node3D = $RollupDoor/SM_SSF_Rollup_Door_A/SM_SSF_Rollup_Door_A_PIVOT_Curtain
@onready var _latch: Node3D = $Hasp
@onready var _door_collider: CollisionShape3D = $ClosedDoor
@onready var _latch_closed_y: float = _latch.position.y
@onready var _lock_pose: Transform3D = lock.transform


func close() -> void:
	_set_roll(1.0)
	set_entry_open(false)
	lock.transform = _lock_pose
	lock.show()


func set_entry_open(open: bool) -> void:
	_door_collider.set_deferred(&"disabled", open)


func roll_up(tween: Tween, seconds: float) -> void:
	# The latch rides a slat at its original height relative to the header without shrinking.
	tween.tween_method(_set_roll, 1.0, 0.025, seconds).set_trans(Tween.TRANS_SINE)


func door_front() -> float:
	return _door_collider.position.z + (_door_collider.shape as BoxShape3D).size.z * 0.5


func in_approach_zone(point: Vector3, depth: float) -> bool:
	var local: Vector3 = to_local(point)
	return local.x >= 0.0 and local.x <= 3.0 and local.z > door_front() and local.z <= door_front() + depth


func in_peek_strip(point: Vector3, depth: float, radius: float) -> bool:
	var local: Vector3 = to_local(point)
	var margin: float = radius + 0.02
	return (
		local.x >= PEEK_SIDE_INSET + margin and local.x <= 3.0 - PEEK_SIDE_INSET - margin
		and local.z >= door_front() + radius - 0.01 and local.z <= door_front() + depth - margin
	)


func occupies_doorway_or_interior(point: Vector3, radius: float) -> bool:
	var local: Vector3 = to_local(point)
	return local.x > -radius and local.x < 3.0 + radius and local.z < door_front() + radius and local.z > -3.0 - radius


func lock_position() -> Vector3:
	return to_global(_lock_pose.origin)


func _set_roll(scale_y: float) -> void:
	_curtain.scale.y = scale_y
	var header_y: float = to_local(_curtain.global_position).y
	_latch.position.y = lerpf(header_y, _latch_closed_y, scale_y)
	_latch.visible = scale_y > 0.14
