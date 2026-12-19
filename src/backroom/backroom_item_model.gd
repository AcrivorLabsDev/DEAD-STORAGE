class_name BackroomItemModel
extends Node3D
## Fits imported item meshes to a bench collision footprint or a centered inspection pivot.

var dimensions: Vector3


func fit(asset_path: String, minimum: float, maximum: float, centered: bool) -> void:
	var packed: PackedScene = load(asset_path) as PackedScene
	var asset: Node3D = packed.instantiate() as Node3D
	add_child(asset)
	var bounds: AABB
	var found_mesh: bool = false
	for descendant: Node in asset.find_children("*", "MeshInstance3D", true, false):
		var mesh: MeshInstance3D = descendant as MeshInstance3D
		var mesh_bounds: AABB = _model_transform(mesh) * mesh.get_aabb()
		bounds = bounds.merge(mesh_bounds) if found_mesh else mesh_bounds
		found_mesh = true
	var largest: float = maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	var factor: float = clampf(largest, minimum, maximum) / maxf(largest, 0.001)
	var pivot: Vector3 = bounds.get_center()
	if not centered:
		pivot.y = bounds.position.y
	asset.transform = Transform3D(Basis.from_scale(Vector3.ONE * factor), -pivot * factor) * asset.transform
	dimensions = bounds.size * factor
	for descendant: Node in asset.find_children("*", "CollisionObject3D", true, false):
		var collider: CollisionObject3D = descendant as CollisionObject3D
		collider.collision_layer = 0
		collider.collision_mask = 0


func _model_transform(node: Node3D) -> Transform3D:
	var pose: Transform3D = node.transform
	var parent: Node3D = node.get_parent_node_3d()
	while parent != self and parent != null:
		pose = parent.transform * pose
		parent = parent.get_parent_node_3d()
	return pose
