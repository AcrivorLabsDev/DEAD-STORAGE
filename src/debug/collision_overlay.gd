extends Node
## Draws the current collision shapes in one viewport while the debug option is enabled.

var _wires: Dictionary[CollisionShape3D, MeshInstance3D]
var _material: ShaderMaterial = ShaderMaterial.new()
var _box_wire: ImmediateMesh = ImmediateMesh.new()


func _ready() -> void:
	_material.shader = preload("res://src/debug/collision_overlay.gdshader")
	_build_box_wire()
	var viewport: Viewport = get_viewport()
	for node: Node in viewport.find_children("*", "CollisionShape3D", true, false):
		_add_wire(node as CollisionShape3D)
	get_tree().node_added.connect(_on_node_added)
	get_tree().node_removed.connect(_on_node_removed)


func _process(_delta: float) -> void:
	for collider: CollisionShape3D in _wires:
		var wire: MeshInstance3D = _wires[collider]
		var body: CollisionObject3D = collider.get_parent() as CollisionObject3D
		wire.visible = not Debug.clean_view and collider.shape != null and not collider.disabled and body != null and (
			body.collision_layer != 0 or body.collision_mask != 0)
		if wire.visible:
			var box: BoxShape3D = collider.shape as BoxShape3D
			var wire_mesh: Mesh = _box_wire
			if box == null:
				wire_mesh = collider.shape.get_debug_mesh()
			wire.mesh = wire_mesh
			wire.scale = box.size if box != null else Vector3.ONE


func _exit_tree() -> void:
	for wire: MeshInstance3D in _wires.values():
		wire.hide()
		wire.queue_free()
	_wires.clear()


func _on_node_added(node: Node) -> void:
	if node is CollisionShape3D and node.get_viewport() == get_viewport():
		_add_wire.call_deferred(node)


func _on_node_removed(node: Node) -> void:
	if node is CollisionShape3D:
		var wire: MeshInstance3D = _wires.get(node)
		_wires.erase(node)
		if is_instance_valid(wire):
			wire.queue_free()


func _add_wire(collider: CollisionShape3D) -> void:
	if not is_instance_valid(collider) or not collider.is_inside_tree() or not is_inside_tree():
		return
	if collider.get_viewport() != get_viewport() or _wires.has(collider):
		return
	var wire: MeshInstance3D = MeshInstance3D.new()
	wire.material_override = _material
	wire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	collider.add_child(wire)
	_wires[collider] = wire



func _build_box_wire() -> void:
	# Sharing a centered unit wire keeps box faces free of diagonal edges.
	_box_wire.surface_begin(Mesh.PRIMITIVE_LINES)
	for axis: int in 3:
		for first: float in [-0.5, 0.5]:
			for second: float in [-0.5, 0.5]:
				var edge: Vector3
				edge[(axis + 1) % 3] = first
				edge[(axis + 2) % 3] = second
				edge[axis] = -0.5
				_box_wire.surface_add_vertex(edge)
				edge[axis] = 0.5
				_box_wire.surface_add_vertex(edge)
	_box_wire.surface_end()
