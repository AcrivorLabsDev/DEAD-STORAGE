class_name Carryable
extends Interactable
## Holds the physics and placement state for a rigid object that one player can carry.

enum Weight { LIGHT, HEAVY }

@export var drop_prompt_key: StringName = &"HUD_DROP"
@export var weight: Weight = Weight.LIGHT
@export var shape: CollisionShape3D
@export var visuals: Node3D

var carrier: Node
var _snap: Interactable
var _world_layer: int
var _world_mask: int

@onready var body: RigidBody3D = get_parent() as RigidBody3D


func _ready() -> void:
	super._ready()
	_world_layer = body.collision_layer
	_world_mask = body.collision_mask
	# Some glTFs import with static colliders that would compete with this rigid body.
	if visuals != null:
		for imported: Node in visuals.find_children("*", "CollisionObject3D", true, false):
			var collider: CollisionObject3D = imported as CollisionObject3D
			collider.collision_layer = 0
			collider.collision_mask = 0
	body.continuous_cd = true
	interacted.connect(_on_interacted)


func can_interact(actor: Node) -> bool:
	return super.can_interact(actor) and carrier == null and actor is StoragePlayer and actor.carried == null


func pick_up(actor: Node) -> bool:
	if not can_interact(actor):
		return false
	carrier = actor
	_snap = null
	body.freeze = true
	body.collision_layer = 0
	body.collision_mask = 0
	return true


func release_at(pose: Transform3D, snap: Interactable = null) -> void:
	carrier = null
	_snap = snap
	body.global_transform = pose
	body.reset_physics_interpolation()
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	body.collision_layer = _world_layer
	body.collision_mask = _world_mask
	body.freeze = snap != null
	body.sleeping = false


func snap_point() -> Interactable:
	return _snap


func is_on_snap(snap: Interactable) -> bool:
	return _snap == snap



func _on_interacted(actor: Node) -> void:
	(actor as StoragePlayer).take(self)
