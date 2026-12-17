extends Node
## Presents a fixed-resolution world behind the native-resolution interface.

@onready var _container: SubViewportContainer = %GameViewport
@onready var _world_viewport: SubViewport = %WorldViewport
@onready var _ui_layer: CanvasLayer = %UILayer


func _ready() -> void:
	get_viewport().size_changed.connect(_resize_world)
	Settings.internal_resolution_changed.connect(_resize_world)
	_resize_world()
	Debug.add_menu(_ui_layer, _world_viewport)


func _resize_world() -> void:
	var window_size: Vector2 = get_viewport().get_visible_rect().size
	var resolution: Vector2 = Vector2(Settings.internal_resolution)
	if Settings.internal_resolution == Settings.NATIVE:
		resolution = window_size
	# A uniform scale keeps the fixed-size image undistorted on 16:10 windows.
	var fit: float = minf(window_size.x / resolution.x, window_size.y / resolution.y)
	_container.size = resolution
	_container.scale = Vector2.ONE * fit
	_container.position = ((window_size - resolution * fit) * 0.5).round()
