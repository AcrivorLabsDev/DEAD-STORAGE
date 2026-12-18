extends Node
## Loads developer tools only in a local debug build.

const MENU_PATH: String = "res://src/debug/debug_menu.tscn"


func add_menu(layer: CanvasLayer, world_viewport: SubViewport, actions: Dictionary = {}, on_visibility: Callable = Callable()) -> void:
	## Load by path so shipping presets can omit the entire debug scene.
	if not OS.is_debug_build() or OS.has_feature("demo") or OS.has_feature("release"):
		return
	var menu_scene: PackedScene = load(MENU_PATH) as PackedScene
	var menu: Control = menu_scene.instantiate() as Control
	menu.set("world_viewport", world_viewport)
	layer.add_child(menu)
	# Attach after _ready hides the panel so its first signal comes from F1.
	menu.call(&"add_actions", actions)
	if on_visibility.is_valid():
		menu.visibility_changed.connect(func() -> void: on_visibility.call(menu.visible))
