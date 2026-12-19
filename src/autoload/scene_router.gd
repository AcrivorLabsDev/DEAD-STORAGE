extends Node
## Owns phase transitions and the pause overlay across gameplay scenes.

const TITLE: String = "res://src/main.tscn"
const TEST_ROOM: String = "res://src/world/test_room.tscn"
const BACKROOM: String = "res://src/world/backroom.tscn"
const DAY_SUMMARY: String = "res://src/backroom/day_summary.tscn"
const FACILITY_TEST: String = "res://src/world/facility_gravel_hill.tscn"
const PSX_TEST: String = "res://src/debug/psx_test.tscn"
const PAUSE_MENU: PackedScene = preload("res://src/ui/pause_menu.tscn")
const FADE_SECONDS: float = 1.0

var _layer: CanvasLayer
var _fade: ColorRect
var _pause_menu: MenuScreen
var _transitioning: bool = false
var _queued_pause: bool = false
var _previous_mouse_mode: Input.MouseMode
var _window_unfocused: bool = false


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_layer = CanvasLayer.new()
	_layer.layer = 45
	add_child(_layer)
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.hide()
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(_fade)
	get_window().focus_exited.connect(_on_focus_lost)
	get_window().focus_entered.connect(_on_focus_gained)


func can_start_run() -> bool:
	return ResourceLoader.exists(FACILITY_TEST)


func start_run(seed_text: String) -> Error:
	if _transitioning:
		return ERR_BUSY
	if not can_start_run():
		return ERR_UNAVAILABLE
	RunState.week = 1
	RunState.day = 1
	RunState.cash = int(Data.table("economy")["starting_cash"])
	RunState.marks = 0
	RunState.reset_tools()
	RunState.items.clear()
	RunState.boxes.clear()
	RunState.won_units.clear()
	RunState.backroom_inventory.clear()
	RunState.history.clear()
	Rng.start_run(Rng.make_seed_code() if seed_text.strip_edges().is_empty() else seed_text)
	return go_to_phase(RunState.Phase.DUSK)


func go_to_phase(phase: RunState.Phase) -> Error:
	if _transitioning:
		return ERR_BUSY
	match phase:
		RunState.Phase.MAIN_MENU:
			_transition(TITLE, phase)
		RunState.Phase.DUSK:
			if not can_start_run():
				return ERR_UNAVAILABLE
			_transition(FACILITY_TEST, RunState.Phase.DUSK)
		RunState.Phase.EVENING:
			_transition(BACKROOM, phase)
		RunState.Phase.DAY_SUMMARY:
			_transition(DAY_SUMMARY, phase)
		_:
			return ERR_UNAVAILABLE
	return OK


func open_next_auction() -> Error:
	if _transitioning:
		return ERR_BUSY
	if RunState.phase != RunState.Phase.DAY_SUMMARY or not can_start_run():
		return ERR_UNAVAILABLE
	_transition(FACILITY_TEST, RunState.Phase.DUSK, true)
	return OK


func open_test_room() -> void:
	if not _transitioning and ResourceLoader.exists(TEST_ROOM):
		_transition(TEST_ROOM, RunState.Phase.EVENING)


func open_facility_test() -> void:
	if not _transitioning and ResourceLoader.exists(FACILITY_TEST):
		start_run(RunState.seed_code)


func open_psx_test() -> void:
	if not _transitioning and ResourceLoader.exists(PSX_TEST):
		_transition(PSX_TEST, RunState.Phase.DUSK)


func return_to_title() -> void:
	go_to_phase(RunState.Phase.MAIN_MENU)


func _input(event: InputEvent) -> void:
	if not _transitioning:
		return
	if event.is_action_pressed(&"pause", false, true):
		_queued_pause = true
	get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause", false, true) and _is_gameplay():
		get_viewport().set_input_as_handled()
		if is_instance_valid(_pause_menu):
			_pause_menu.back()
		else:
			_open_pause()


func _is_gameplay() -> bool:
	var scene: Node = get_tree().current_scene
	# Running the test room directly from the editor should still exercise pause.
	return scene != null and scene.scene_file_path != TITLE


func _on_focus_lost() -> void:
	_window_unfocused = true
	if bool(Settings.preference("gameplay", "pause_on_focus_loss")):
		request_pause()


func request_pause() -> void:
	if _transitioning:
		_queued_pause = true
	elif _is_gameplay():
		_open_pause()


func _on_focus_gained() -> void:
	_window_unfocused = false


func _open_pause() -> void:
	if is_instance_valid(_pause_menu):
		return
	_previous_mouse_mode = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	_pause_menu = PAUSE_MENU.instantiate() as MenuScreen
	(_pause_menu as Node).connect(&"resumed", _resume)
	_layer.add_child(_pause_menu)


func _resume() -> void:
	if not is_instance_valid(_pause_menu):
		return
	_pause_menu.hide()
	_pause_menu.queue_free()
	_pause_menu = null
	get_tree().paused = false
	Input.mouse_mode = _previous_mouse_mode


func _transition(path: String, phase: RunState.Phase, advance_day: bool = false) -> void:
	_transitioning = true
	_fade.modulate.a = 0.0
	_fade.show()
	_fade.move_to_front()
	await create_tween().tween_property(_fade, "modulate:a", 1.0, FADE_SECONDS * 0.5).finished
	_resume()
	var result: Error = get_tree().change_scene_to_file(path)
	if result == OK:
		if advance_day:
			RunState.advance_day()
			if RunState.seed_code.is_empty():
				Rng.start_run(Rng.make_seed_code())
		RunState.phase = phase
		if phase == RunState.Phase.MAIN_MENU:
			RunState.seed_code = ""
		await get_tree().scene_changed
	else:
		push_error("Unable to open %s: %s" % [path, error_string(result)])
	await create_tween().tween_property(_fade, "modulate:a", 0.0, FADE_SECONDS * 0.5).finished
	_fade.hide()
	_transitioning = false
	var pause_after: bool = _queued_pause or (_window_unfocused and bool(Settings.preference("gameplay", "pause_on_focus_loss")))
	_queued_pause = false
	if pause_after and _is_gameplay():
		_open_pause()
