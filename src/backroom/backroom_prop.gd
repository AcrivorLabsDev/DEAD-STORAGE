class_name BackroomProp
extends Carryable
## Gives a delivered box or catalog item the interaction appropriate to its current position.

signal lifted(prop: BackroomProp)
signal released(prop: BackroomProp)
signal cut_requested(prop: BackroomProp)
signal inspect_requested(prop: BackroomProp)

var inventory_id: StringName
var unit_number: int
var box_data: BoxData
var item_data: ItemData
var cut_seconds: float
var bench_snap: SnapPoint
var accessible: bool = true
var _allow_item_pickup: bool = false


func can_interact(actor: Node) -> bool:
	return accessible and super.can_interact(actor)


func activate(actor: Node) -> void:
	if not can_interact(actor):
		return
	if item_data != null:
		inspect_requested.emit(self)
	elif is_on_snap(bench_snap):
		cut_requested.emit(self)
	else:
		super.activate(actor)


func pick_up(actor: Node) -> bool:
	if item_data != null and not _allow_item_pickup:
		return false
	if not super.pick_up(actor):
		return false
	body.show()
	_update_action()
	lifted.emit(self)
	return true


func take_inspected(player: StoragePlayer) -> bool:
	_allow_item_pickup = true
	var taken: bool = player.take(self)
	_allow_item_pickup = false
	return taken


func release_at(pose: Transform3D, snap: Interactable = null) -> void:
	super.release_at(pose, snap)
	_update_action()
	released.emit(self)


func _update_action() -> void:
	var on_bench: bool = box_data != null and is_instance_valid(bench_snap) and is_on_snap(bench_snap)
	hold_seconds = cut_seconds if on_bench else 0.0
	if item_data != null:
		prompt_key = &"BACKROOM_INSPECT"
	else:
		prompt_key = &"BACKROOM_CUT" if on_bench else &"BACKROOM_TAKE_BOX"
