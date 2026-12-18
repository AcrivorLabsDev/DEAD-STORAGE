extends GamePresentation
## Connects the developer room fixtures to the reusable player, HUD and subtitles.

const BOX: PackedScene = preload("res://src/world/test_box.tscn")

@onready var _player: StoragePlayer = _world_art.get_node("%Player")
@onready var _spawn: Marker3D = _world_art.get_node("%Spawn")
@onready var _overhead: SpotLight3D = _world_art.get_node("%Overhead")
@onready var _environment: WorldEnvironment = _world_art.get_node("%Environment")
@onready var _switch: Interactable = _world_art.get_node("%LightSwitch")
@onready var _side_sound: Marker3D = _world_art.get_node("%SideSound")
@onready var _hud: InteractionHud = %InteractionHud
@onready var _subtitles: GameSubtitles = %Subtitles


func _ready() -> void:
	if RunState.phase == RunState.Phase.MAIN_MENU:
		RunState.phase = RunState.Phase.EVENING
	_materializer.receive_spot_shadows = true
	super._ready()
	_subtitles.camera = _player.camera
	_player.interactor.prompt_changed.connect(_hud.set_prompt)
	_player.interactor.hold_progressed.connect(_hud.set_hold_progress)
	_player.carrying_changed.connect(_hud.set_carrying)
	_player.equipped_tool_changed.connect(_hud.set_equipped_tool)
	_switch.interacted.connect(_toggle_light)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	# Captured motion belongs to the window rather than the embedded world GUI.
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_player.add_mouse_look(event.screen_relative)


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _attach_debug_ui() -> void:
	Debug.add_menu(_ui_layer, _world_viewport, {
		"DEBUG_PLAYER_NOCLIP": _toggle_noclip,
		"DEBUG_PLAYER_TELEPORT": _teleport,
		"DEBUG_PLAYER_BOX": _spawn_box,
		"DEBUG_PLAYER_SUBTITLES": _test_subtitles,
		"DEBUG_PLAYER_SHAKE": _test_shake,
		"DEBUG_PSX_BACK": SceneRouter.return_to_title,
	}, _set_debug_open)


func _set_debug_open(open: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
	_player.set_controls_blocked(open)
	_hud.visible = not open


func _toggle_light(_actor: Node) -> void:
	_overhead.visible = not _overhead.visible
	_environment.environment.ambient_light_energy = 0.49 if _overhead.visible else 0.10
	Audio.play_one_shot(&"sfx/backroom/light_switch")


func _toggle_noclip() -> void:
	_player.set_noclip(not _player.noclip)


func _teleport() -> void:
	_player.teleport_to(_spawn.global_transform)


func _spawn_box() -> void:
	var box: RigidBody3D = BOX.instantiate() as RigidBody3D
	_world_art.add_child(box)
	box.global_position = _spawn.global_position + Vector3(0.85, 1.25, 0.0)
	box.reset_physics_interpolation()
	_materializer.apply_to(box)


func _test_subtitles() -> void:
	Audio.play_cued(&"sfx/night/knock_metal", &"DEBUG_SUBTITLE_METAL", _side_sound)
	Audio.play_cued(&"sfx/night/creak_wood", &"DEBUG_SUBTITLE_WOOD")


func _test_shake() -> void:
	_player.shake(0.035, 1.0)
