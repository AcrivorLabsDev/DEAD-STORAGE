class_name SnapPoint
extends Interactable
## Locates a shelf position and shows a box-sized placement preview.

@export var placement: Marker3D
@export var preview: MeshInstance3D
@export var use_drop_action: bool

var accepts: Callable
var _occupant: Carryable


func _ready() -> void:
	super._ready()
	interacted.connect(_on_interacted)


func _on_interacted(actor: Node) -> void:
	(actor as StoragePlayer).place(self)


func can_interact(actor: Node) -> bool:
	if not super.can_interact(actor) or actor is not StoragePlayer or actor.carried == null:
		return false
	if is_instance_valid(_occupant) and _occupant.is_on_snap(self):
		return false
	var allowed: bool = not accepts.is_valid() or accepts.call(actor.carried)
	return allowed and actor.can_place(placement.global_transform)


func can_place_carried(actor: StoragePlayer) -> bool:
	return can_interact(actor)


func show_preview(item: Carryable) -> void:
	preview.visible = item != null
	if item == null:
		return
	var box: BoxShape3D = item.shape.shape as BoxShape3D
	if box != null:
		(preview.mesh as BoxMesh).size = box.size
	preview.transform = item.shape.transform


func place(item: Carryable) -> void:
	_occupant = item
	item.release_at(placement.global_transform, self)
	show_preview(null)
