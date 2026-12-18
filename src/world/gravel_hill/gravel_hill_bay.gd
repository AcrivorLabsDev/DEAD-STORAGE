class_name GravelHillBay
extends StaticBody3D
## Keeps the curtain, attached hardware and threshold collision in sync.

const PEEK_SIDE_INSET: float = 0.28
const TAG_FONT: Font = preload("res://assets/fonts/special_elite/SpecialElite-Regular.ttf")

var _closing: Tween
var _tag: MeshInstance3D

@onready var interior: Node3D = $Interior
@onready var threshold: Marker3D = $Threshold
@onready var lock: Node3D = $Padlock
@onready var _curtain: Node3D = $RollupDoor/SM_SSF_Rollup_Door_A/SM_SSF_Rollup_Door_A_PIVOT_Curtain
@onready var _latch: Node3D = $Hasp
@onready var _door_collider: CollisionShape3D = $ClosedDoor
@onready var _latch_closed_y: float = _latch.position.y
@onready var _lock_pose: Transform3D = lock.transform


func close() -> void:
	if _closing != null:
		_closing.kill()
		_closing = null
	_reset_door()


func _reset_door() -> void:
	_set_roll(1.0)
	set_entry_open(false)
	lock.transform = _lock_pose
	lock.show()


func set_entry_open(open: bool) -> void:
	_door_collider.set_deferred(&"disabled", open)


func roll_up(tween: Tween, seconds: float) -> void:
	# The latch rides a slat at its original height relative to the header without shrinking.
	tween.tween_method(_set_roll, 1.0, 0.025, seconds).set_trans(Tween.TRANS_SINE)


func seal(winner_tag: String, seconds: float) -> void:
	set_entry_open(false)
	Audio.play_cued(&"sfx/facility/door_rollup_slam", &"SUBTITLE_ROLLUP", threshold, seconds)
	_closing = create_tween()
	_closing.tween_method(_set_roll, _curtain.scale.y, 1.0, seconds).set_trans(Tween.TRANS_SINE)
	_closing.tween_callback(_finish_seal.bind(winner_tag))


func _finish_seal(winner_tag: String) -> void:
	_closing = null
	_reset_door()
	if _tag != null:
		_tag.queue_free()
		_tag = null
	if not winner_tag.is_empty():
		_make_tag(winner_tag)


func _make_tag(text: String) -> void:
	_tag = MeshInstance3D.new()
	_tag.name = "WinnerTag"
	add_child(_tag)
	_tag.position = _lock_pose.origin + Vector3(0.08, -0.035, 0.065)
	_tag.rotation_degrees.z = -11.0
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.18, 0.09)
	_tag.mesh = quad
	var lettering: SubViewport = SubViewport.new()
	lettering.disable_3d = true
	lettering.size = Vector2i(256, 126)
	lettering.render_target_update_mode = SubViewport.UPDATE_ONCE
	_tag.add_child(lettering)
	var stock: ColorRect = ColorRect.new()
	stock.color = Color("#d6aa70")
	stock.size = Vector2(lettering.size)
	lettering.add_child(stock)
	var label: Label = Label.new()
	label.size = stock.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override(&"font", TAG_FONT)
	label.add_theme_font_size_override(&"font_size", 64 if text.length() <= 6 else 44)
	label.add_theme_color_override(&"font_color", Color("#29190f"))
	label.text = text
	stock.add_child(label)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = lettering.get_texture()
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_tag.material_override = material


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
