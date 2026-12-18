class_name GravelHillBay
extends StaticBody3D
## Keeps the kit's curtain, lock and interior anchors together.

@onready var interior: Node3D = $Interior
@onready var threshold: Marker3D = $Threshold
@onready var lock: Node3D = $Padlock
@onready var _curtain: Node3D = $RollupDoor/SM_SSF_Rollup_Door_A/SM_SSF_Rollup_Door_A_PIVOT_Curtain
@onready var _lock_pose: Transform3D = lock.transform


func close() -> void:
	_curtain.scale.y = 1.0
	lock.transform = _lock_pose
	lock.show()


func roll_up(tween: Tween, seconds: float) -> void:
	# The kit's curtain pivot is directly below the header. Compress its vertical travel into the roll.
	tween.tween_property(_curtain, "scale:y", 0.025, seconds).set_trans(Tween.TRANS_SINE)


func lock_position() -> Vector3:
	return to_global(_lock_pose.origin)
