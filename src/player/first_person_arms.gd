class_name FirstPersonArms
extends CanvasLayer
## Composites the Drillimpact rig through a separate camera so world geometry cannot cut through it.

const TOOL_MODELS: Array[PackedScene] = [
	preload("res://assets/props/tools/flashlight.glb"),
	preload("res://assets/props/tools/stethoscope.glb"),
	preload("res://assets/props/tools/thermal_scanner.glb"),
	preload("res://assets/props/tools/uv_flashlight.glb"),
]
const TOOL_SCALES: Array[float] = [1.0, 0.027, 0.52, 1.15]
const TOOL_ROTATIONS: Array[Vector3] = [
	Vector3(0, 90, 0), Vector3(0, 0, -10), Vector3(0, 180, 0), Vector3.ZERO,
]

var _animation: AnimationPlayer
var _rig_origin: Vector3
var _idle_time: float
var _tools: Dictionary[int, Node3D]
var _shown_tool: Node3D
var _tool_mount: BoneAttachment3D

@onready var _viewport: SubViewport = %ArmsViewport
@onready var _image: TextureRect = %ArmsImage
@onready var _rig: Node3D = %Rig
@onready var _camera: Camera3D = %ArmsCamera


func _ready() -> void:
	_rig_origin = _rig.position
	var root: Node3D = %ArmsModel
	_animation = root.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var skeleton: Skeleton3D = root.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_tool_mount = BoneAttachment3D.new()
	_tool_mount.bone_name = "hand.R"
	skeleton.add_child(_tool_mount)
	_image.texture = _viewport.get_texture()
	PsxMaterializer.new().apply_to(_rig)
	var world_viewport: Viewport = get_viewport()
	world_viewport.size_changed.connect(_resize)
	_resize()


func set_pose(slot: int, item: Carryable) -> void:
	if _shown_tool != null:
		_shown_tool.hide()
		_shown_tool = null
	var tool_owned: bool = slot == 0 or StoragePlayer.TOOL_IDS[slot] in RunState.owned_tools
	_image.visible = item != null or tool_owned
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if _image.visible else SubViewport.UPDATE_DISABLED
	if not _image.visible:
		return
	_camera.position = Vector3(0, 1.94, 0.57) if item != null else Vector3(0, 1.79, 0.26)
	var pose: StringName = &"relax" if item != null else &"knife_idle"
	_animation.play(pose)
	_animation.seek(0.1, true)
	_animation.pause()
	if item == null:
		_shown_tool = _tools.get(slot)
		if _shown_tool == null:
			_shown_tool = TOOL_MODELS[slot].instantiate() as Node3D
			_tool_mount.add_child(_shown_tool)
			_shown_tool.scale = Vector3.ONE * TOOL_SCALES[slot]
			_shown_tool.rotation_degrees = TOOL_ROTATIONS[slot]
			_shown_tool.position = Vector3(0.015, 0.065, 0.015)
			PsxMaterializer.new().apply_to(_shown_tool)
			_tools[slot] = _shown_tool
		_shown_tool.show()


func sway(delta: float, turn: Vector2, bob: float) -> void:
	_idle_time += delta
	_rig.position = _rig_origin + Vector3(turn.x * 0.09, bob - turn.y * 0.09 + sin(_idle_time * 2.0) * 0.007, 0.0)


func _resize() -> void:
	_viewport.size = Vector2i(get_viewport().get_visible_rect().size)
