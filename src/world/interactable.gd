class_name Interactable
extends Node
## Adds a press or hold action to its parent collision object.

signal interacted(actor: Node)

@export var prompt_key: StringName
@export var enabled: bool = true
@export_range(0.0, 10.0, 0.1, "or_greater", "suffix:s") var hold_seconds: float = 0.0


func _ready() -> void:
	get_parent().set_meta(&"interactable", self)


func can_interact(_actor: Node) -> bool:
	return enabled


func activate(actor: Node) -> void:
	if can_interact(actor):
		interacted.emit(actor)


static func on_collider(collider: Object) -> Interactable:
	if collider != null and collider.has_meta(&"interactable"):
		return collider.get_meta(&"interactable") as Interactable
	return null
