class_name GamePresentation
extends Node
## Presents a fixed-resolution world behind the native-resolution interface.

var _materializer: PsxMaterializer = PsxMaterializer.new()
var _world_pass: MeshInstance3D

@onready var _world_art: Node3D = %WorldArt
@onready var _container: SubViewportContainer = %GameViewport
@onready var _world_viewport: SubViewport = %WorldViewport
@onready var _ui_layer: CanvasLayer = %UILayer


func _ready() -> void:
	get_viewport().size_changed.connect(_resize_world)
	Settings.internal_resolution_changed.connect(_resize_world)
	_resize_world()
	_materializer.apply_to(_world_art)
	_world_pass = PsxLook.add_world_pass(_world_viewport)
	_attach_debug_ui()


func _attach_debug_ui() -> void:
	Debug.add_menu(_ui_layer, _world_viewport)


func _resize_world() -> void:
	var window_size: Vector2 = get_viewport().get_visible_rect().size
	var resolution: Vector2 = Vector2(Settings.internal_resolution)
	if Settings.internal_resolution == Settings.NATIVE:
		resolution = window_size
	# A uniform scale keeps the fixed-size image undistorted on 16:10 windows.
	var fit: float = minf(window_size.x / resolution.x, window_size.y / resolution.y)
	PsxLook.snap_resolution = Vector2i(resolution)
	_container.size = resolution
	_container.scale = Vector2.ONE * fit
	_container.position = ((window_size - resolution * fit) * 0.5).round()
