extends TestCase
## Guards the menu layout scale and the independent world render resolution.


func test_4k_canvas_scale_preserves_world_render_modes() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var window: Window = tree.root
	var previous_size: Vector2i = window.size
	var previous_resolution: Vector2i = Settings.internal_resolution
	var previous_grid: Vector2i = PsxLook.snap_resolution
	var scene: PackedScene = load("res://src/main.tscn") as PackedScene
	var presentation: GamePresentation = scene.instantiate() as GamePresentation
	presentation.get_node("UILayer/MainMenu").free()

	assert_eq(window.content_scale_mode, Window.CONTENT_SCALE_MODE_CANVAS_ITEMS)
	assert_eq(window.content_scale_aspect, Window.CONTENT_SCALE_ASPECT_EXPAND)
	window.size = Vector2i(1280, 800)
	assert_eq(window.get_visible_rect().size, Vector2(1280, 800))
	window.size = Vector2i(3840, 2160)
	assert_almost_eq(window.get_stretch_transform().get_scale().y, 2.7, 0.002)

	Settings.internal_resolution = Settings.DEFAULT_RESOLUTION
	window.add_child(presentation)
	assert_eq(PsxLook.snap_resolution, Vector2i(640, 360))
	Settings.internal_resolution = Settings.NATIVE
	assert_eq(PsxLook.snap_resolution, window.size)

	presentation.free()
	window.size = previous_size
	Settings.internal_resolution = previous_resolution
	PsxLook.snap_resolution = previous_grid
