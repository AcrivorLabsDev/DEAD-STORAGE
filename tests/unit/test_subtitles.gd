extends TestCase
## Verifies that the built caption scene applies preferences, direction and expiry.

const SUBTITLE_SCENE: PackedScene = preload("res://src/ui/subtitles.tscn")


func test_subtitle_stack_direction_settings_and_fade() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var stage: Node3D = Node3D.new()
	tree.root.add_child(stage)
	var camera: Camera3D = Camera3D.new()
	stage.add_child(camera)
	var source: Node3D = Node3D.new()
	source.position = Vector3(-4, 0, -1)
	stage.add_child(source)
	var subtitles: GameSubtitles = SUBTITLE_SCENE.instantiate() as GameSubtitles
	stage.add_child(subtitles)
	subtitles.camera = camera
	var prior_enabled: bool = Settings.preference("accessibility", "subtitles")
	var prior_directions: bool = Settings.preference("accessibility", "subtitle_directions")
	var prior_size: String = Settings.preference("accessibility", "subtitle_size")
	var prior_opacity: int = Settings.preference("accessibility", "subtitle_opacity")
	Settings.set_preference("accessibility", "subtitles", true)
	Settings.set_preference("accessibility", "subtitle_directions", true)
	Settings.set_preference("accessibility", "subtitle_size", "large")
	Settings.set_preference("accessibility", "subtitle_opacity", 77)
	Events.subtitle_started.emit(&"DEBUG_SUBTITLE_METAL", &"DEBUG_TITLE", 0.5, source)
	Events.subtitle_started.emit(&"DEBUG_SUBTITLE_WOOD", &"", 0.5, null)
	var directional: PanelContainer = subtitles.get_child(1) as PanelContainer
	var labels: HBoxContainer = directional.get_child(0) as HBoxContainer
	var arrow: Label = labels.get_child(0) as Label
	var speaker: Label = labels.get_child(1) as Label
	var text: Label = labels.get_child(2) as Label
	assert_true(directional.visible)
	assert_true(arrow.visible)
	assert_eq(arrow.text, "←")
	assert_true(speaker.visible)
	assert_eq(text.get_theme_font_size(&"font_size"), 32)
	assert_almost_eq((directional.get_theme_stylebox(&"panel") as StyleBoxFlat).bg_color.a, 0.77)
	Settings.set_preference("accessibility", "subtitle_directions", false)
	subtitles._process(0.65)
	assert_true(directional.modulate.a < 1.0)
	assert_false(arrow.visible)
	subtitles._process(0.4)
	assert_false(directional.visible)
	Settings.set_preference("accessibility", "subtitles", prior_enabled)
	Settings.set_preference("accessibility", "subtitle_directions", prior_directions)
	Settings.set_preference("accessibility", "subtitle_size", prior_size)
	Settings.set_preference("accessibility", "subtitle_opacity", prior_opacity)
	stage.free()
