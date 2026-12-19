extends Node
## Loads developer tools only in a local debug build.

## Night clocks can suspend their own ticking while the clean view is enabled.
signal clean_view_changed(enabled: bool)

var clean_view: bool = false
var night_clock_paused: bool:
	get:
		return clean_view and RunState.phase == RunState.Phase.NIGHT

var _clean_scene: Node

const MENU_PATH: String = "res://src/debug/debug_menu.tscn"


func add_menu(layer: CanvasLayer, world_viewport: SubViewport, actions: Dictionary = {}, on_visibility: Callable = Callable()) -> Control:
	## Load by path so shipping presets can omit the entire debug scene.
	if not _is_dev_build():
		return null
	var menu_scene: PackedScene = load(MENU_PATH) as PackedScene
	var menu: Control = menu_scene.instantiate() as Control
	menu.set("world_viewport", world_viewport)
	layer.add_child(menu)
	# Attach after _ready hides the panel so its first signal comes from F1.
	menu.call(&"add_actions", actions)
	if on_visibility.is_valid():
		menu.visibility_changed.connect(func() -> void: on_visibility.call(menu.visible))
	return menu


func presentation_exited(scene: Node) -> void:
	if _clean_scene == scene:
		_clean_scene = null
		clean_view = false
		clean_view_changed.emit(false)


func _is_dev_build() -> bool:
	return OS.is_debug_build() and not OS.has_feature("demo") and not OS.has_feature("release")


func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo or (key.keycode != KEY_F9 and key.keycode != KEY_F10 and key.physical_keycode != KEY_F9 and key.physical_keycode != KEY_F10):
		return
	if not _is_dev_build():
		return
	var scene: GamePresentation = get_tree().current_scene as GamePresentation
	if scene == null:
		return
	get_viewport().set_input_as_handled()
	if key.keycode == KEY_F9 or key.physical_keycode == KEY_F9:
		clean_view = not clean_view
		_clean_scene = scene if clean_view else null
		scene.set_clean_view(clean_view)
		clean_view_changed.emit(clean_view)
	elif DisplayServer.get_name() != "headless":
		_save_frame(scene)


func _save_frame(scene: GamePresentation) -> void:
	var filename: String = scene.scene_file_path.get_file().get_basename()
	var stamp: String = Time.get_datetime_string_from_system().replace(":", "-")
	var folder: String = "user://screenshots"
	var error: Error = DirAccess.make_dir_recursive_absolute(folder)
	if error != OK:
		push_error("Screenshot directory: %s" % error_string(error))
		return
	var image: Image = await scene.capture_world_frame()
	if image != null:
		image.resize(1920, 1080, Image.INTERPOLATE_NEAREST)
		var path: String = folder.path_join("%s_%s.png" % [stamp, filename])
		var suffix: int = 2
		while FileAccess.file_exists(path):
			path = folder.path_join("%s_%s_%d.png" % [stamp, filename, suffix])
			suffix += 1
		error = image.save_png(path)
		if error == OK:
			print("Screenshot saved: %s" % ProjectSettings.globalize_path(path))
		else:
			push_error("Screenshot save: %s" % error_string(error))
