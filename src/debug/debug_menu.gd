extends PanelContainer
## Displays live render counters and development controls while open.

const COLLISION_OVERLAY: Script = preload("res://src/debug/collision_overlay.gd")

var world_viewport: SubViewport
var _collision_overlay: Node
var _sample_in: float = 0.0

@onready var _frames: Label = %Frames
@onready var _draw_calls: Label = %DrawCalls
@onready var _seed: Label = %Seed
@onready var _collisions: CheckButton = %Collisions
@onready var _status: Label = %Status


func _ready() -> void:
	hide()
	set_process(false)
	Debug.clean_view_changed.connect(close_for_screenshot)


func _input(event: InputEvent) -> void:
	if Debug.clean_view or not event.is_action_pressed(&"debug_menu"):
		return
	get_viewport().set_input_as_handled()
	visible = not visible
	set_process(visible)
	if visible:
		_collisions.set_pressed_no_signal(is_instance_valid(_collision_overlay))
		_sample_in = 0.0


func _process(delta: float) -> void:
	_sample_in -= delta
	if _sample_in > 0.0:
		return
	_sample_in = 0.25
	var draws: int = world_viewport.get_render_info(
		Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME
	) + world_viewport.get_render_info(
		Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME
	)
	var fps: int = Engine.get_frames_per_second()
	var refresh: float = DisplayServer.screen_get_refresh_rate(get_window().current_screen)
	_frames.text = tr("DEBUG_FPS_DISPLAY") % [fps, refresh] if refresh > 0.0 else tr("DEBUG_FPS") % fps
	_draw_calls.text = tr("DEBUG_DRAWS") % draws
	var seed_label: String = RunState.seed_code if not RunState.seed_code.is_empty() and not bool(Settings.preference("gameplay", "streamer_mode")) else tr("DEBUG_NO_SEED")
	_seed.text = tr("DEBUG_SEED") % seed_label


func _on_reload_pressed() -> void:
	_status.text = tr("DEBUG_RELOADED") if Data.reload() else tr("DEBUG_RELOAD_FAILED")
	_status.show()


func _on_collisions_toggled(enabled: bool) -> void:
	if enabled and not is_instance_valid(_collision_overlay):
		_collision_overlay = COLLISION_OVERLAY.new() as Node
		_collision_overlay.name = "CollisionOverlay"
		world_viewport.add_child(_collision_overlay)
	elif not enabled and is_instance_valid(_collision_overlay):
		world_viewport.remove_child(_collision_overlay)
		_collision_overlay.queue_free()
		_collision_overlay = null


func _on_psx_test_pressed() -> void:
	SceneRouter.open_psx_test()



func add_actions(actions: Dictionary) -> void:
	var rows: VBoxContainer = %Rows
	for key: String in actions:
		var button: Button = Button.new()
		button.text = key
		button.flat = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(actions[key])
		rows.add_child(button)


func add_number_action(key: String, read_value: Callable, apply_value: Callable) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	%Rows.add_child(row)
	var amount: SpinBox = SpinBox.new()
	amount.allow_greater = true
	amount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(amount)
	var apply: Button = Button.new()
	apply.text = key
	row.add_child(apply)
	visibility_changed.connect(func() -> void:
		if visible:
			amount.set_value_no_signal(read_value.call())
	)
	apply.pressed.connect(func() -> void: apply_value.call(roundi(amount.value)))


func _on_player_test_pressed() -> void:
	SceneRouter.open_test_room()


func _on_facility_test_pressed() -> void:
	SceneRouter.open_facility_test()



func close_for_screenshot(enabled: bool) -> void:
	if enabled and visible:
		hide()
		set_process(false)


func add_choice_action(key: String, ids: Array, apply_value: Callable) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	%Rows.add_child(row)
	var choices: OptionButton = OptionButton.new()
	choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for id: String in ids:
		choices.add_item(tr("BACKROOM_ARCHETYPE_" + id.to_upper()))
		choices.set_item_metadata(choices.item_count - 1, id)
	row.add_child(choices)
	var apply: Button = Button.new()
	apply.text = key
	row.add_child(apply)
	apply.pressed.connect(func() -> void: apply_value.call(choices.get_selected_metadata()))


func show_status(message: String) -> void:
	_status.text = message
	_status.show()


func _on_backroom_test_pressed() -> void:
	if get_tree().current_scene is not Backroom:
		SceneRouter.go_to_phase(RunState.Phase.EVENING)
