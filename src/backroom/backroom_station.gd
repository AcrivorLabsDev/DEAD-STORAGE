class_name BackroomStation
extends SnapPoint
## Makes a group of storage slots or a processing intake reachable through one target.

@export var zone_id: StringName
@export var slot_paths: Array[NodePath]
@export var full_key: StringName
@export var retrieve_key: StringName
@export var enclosed: bool
@export var accepts_boxes: bool

var slots: Array[Marker3D] = []
var zones: ZoneMap
var process_loaded: Callable
var process_key: StringName
var process_hold_seconds: float
var _placement_key: StringName
var _stored: Dictionary[Marker3D, BackroomProp] = {}


func _ready() -> void:
	super._ready()
	_placement_key = prompt_key
	for path: NodePath in slot_paths:
		slots.append(get_node(path) as Marker3D)


func can_interact(actor: Node) -> bool:
	if not enabled or actor is not StoragePlayer or zones == null:
		return false
	hold_seconds = 0.0
	var prop: BackroomProp = actor.carried as BackroomProp
	if prop == null:
		if actor.carried == null and process_loaded.is_valid() and not _stored.is_empty():
			prompt_key = process_key
			hold_seconds = process_hold_seconds
			return true
		prompt_key = retrieve_key
		return not retrieve_key.is_empty() and not _stored.is_empty() and actor.carried == null
	if prop.item_data == null and not accepts_boxes:
		return false
	placement = _free_slot()
	prompt_key = full_key if placement == null else _placement_key
	return true


func activate(actor: Node) -> void:
	if not can_interact(actor):
		return
	var player: StoragePlayer = actor as StoragePlayer
	if player.carried == null:
		var prop: BackroomProp = _stored.values().back()
		if process_loaded.is_valid():
			process_loaded.call(prop)
		else:
			prop.activate(player)
	else:
		player.place(self)


func can_place_carried(actor: StoragePlayer) -> bool:
	if actor.carried == null or not can_interact(actor) or placement == null:
		return false
	return enclosed or use_drop_action or actor.can_place(placement.global_transform)


func show_preview(_item: Carryable) -> void:
	pass


func place(item: Carryable) -> void:
	var prop: BackroomProp = item as BackroomProp
	var slot: Marker3D = _free_slot()
	placement = slot
	_stored[slot] = prop
	item.release_at(slot.global_transform, self)
	if enclosed:
		prop.body.hide()
		prop.body.collision_layer = 0
		prop.body.collision_mask = 0


func release_slot(prop: BackroomProp) -> void:
	for slot: Marker3D in _stored:
		if _stored[slot] == prop:
			_stored.erase(slot)
			break


func loaded_item() -> BackroomProp:
	return null if _stored.is_empty() else _stored.values().front()


func _free_slot() -> Marker3D:
	if zones.capacity_left(zone_id) != 0:
		for slot: Marker3D in slots:
			if not _stored.has(slot):
				return slot
	return null
