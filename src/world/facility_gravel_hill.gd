class_name FacilityGravelHill
extends GamePresentation
## Runs the day's lot inspection and holds the player at the active threshold.

signal peek_finished(unit: UnitData)

@export_range(0.1, 1.0, 0.05) var fog_distance_scale: float = 0.35

var auction_bays: Array[GravelHillBay] = []
var units: Array[UnitData] = []
var _generator: UnitGenerator
var _timing: Dictionary
var _seed: String
var _week: int
var _day: int
var _index: int = 0
var _revision: int = 0
var _archetype: String = ""
var _force_cursed: bool = false
var _debug_open: bool = false
var _show_details: bool = false
var _free_roam: bool = false
var _finished: bool = false
var _awaiting_approach: bool
var _door_open: bool
var _seconds_displayed: int = -1
var _door: DoorSequence = DoorSequence.new()
var _clock: Timer = Timer.new()
var _strip: StaticBody3D
var _dressing: UnitDressing

@onready var _hud: InteractionHud = %InteractionHud
@onready var _lot_sheet: LotSheet = %LotSheet
@onready var _timer_label: Label = %PeekTimer
@onready var _details: Label = %UnitDetails
@onready var _player: StoragePlayer = _world_art.get_node("%Player")
@onready var _bays: Node3D = _world_art.get_node("%Bays")
@onready var _arrival: Marker3D = _world_art.get_node("%Arrival")
@onready var _gate_view: Marker3D = _world_art.get_node("%GateView")
@onready var _subtitles: GameSubtitles = %Subtitles


func _ready() -> void:
	_materializer.receive_spot_shadows = true
	_materializer.fog_distance_scale = fog_distance_scale
	super._ready()
	_subtitles.camera = _player.camera
	_player.interactor.prompt_changed.connect(_hud.set_prompt)
	_player.interactor.hold_progressed.connect(_hud.set_hold_progress)
	_player.carrying_changed.connect(_hud.set_carrying)
	_player.equipped_tool_changed.connect(_hud.set_equipped_tool)
	_details.hide()
	_timer_label.hide()

	_clock.name = "PeekClock"
	_clock.one_shot = true
	_clock.timeout.connect(_finish_peek)
	add_child(_clock)
	_door.name = "DoorSequence"
	_world_art.add_child(_door)
	_materializer.apply_to(_door)
	_door.opened.connect(_on_door_opened)
	RunState.phase = RunState.Phase.DUSK
	if RunState.seed_code.is_empty():
		Rng.start_run(Rng.make_seed_code())
	prepare_day(RunState.seed_code, RunState.week, RunState.day)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not units.is_empty():
		_open_current()


func prepare_day(seed_code: String, week: int, day: int, first_run: bool = false) -> void:
	var tables: Dictionary = {}
	for id: String in UnitGenerator.TABLE_IDS:
		tables[id] = Data.table(id)
	_generator = UnitGenerator.new(tables, first_run)
	_timing = tables["auction"]
	_seed = seed_code
	_week = week
	_day = day
	auction_bays.clear()
	units.clear()
	# Alternate the two groups of three so both halves of the row see use.
	var first_bay: int = ((week + day) % 2) * 3
	for index: int in _generator.units_per_day(day):
		auction_bays.append(_bays.get_child(first_bay + index) as GravelHillBay)
		units.append(_generator.generate(seed_code, week, day, index))


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_player.add_mouse_look(event.screen_relative)
	if event.is_action_pressed(&"clipboard", false, true) and not _debug_open and not Debug.clean_view and not units.is_empty():
		_lot_sheet.visible = not _lot_sheet.visible
		if _lot_sheet.visible:
			Audio.play_one_shot(&"ui/paper")
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	super._process(delta)
	if not _clock.is_stopped():
		_update_timer()


func _physics_process(_delta: float) -> void:
	if _debug_open or not _awaiting_approach:
		return
	var bay: GravelHillBay = auction_bays[_index]
	var timing: Dictionary = _timing["door_sequence"]
	if _door_open:
		if bay.in_peek_strip(_player.global_position, float(timing["peek_strip_depth"]), _player.body_radius()):
			_awaiting_approach = false
			_start_peek()
	elif bay.in_approach_zone(_player.global_position, float(timing["approach_depth"])):
		_awaiting_approach = false
		_door.begin(timing)


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _open_current() -> void:
	_clear_peek()
	_free_roam = false
	_finished = false
	var bay: GravelHillBay = auction_bays[_index]
	var unit: UnitData = units[_index]
	_dressing = UnitDressing.new()
	_dressing.name = "Dressing"
	bay.interior.add_child(_dressing)
	var rng: RandomNumberGenerator = RunRandom.stream(_seed, _week, _day, "dressing_%d_%d" % [_index, _revision])
	_dressing.populate(unit, bay.interior, rng)
	var dressing_materials: PsxMaterializer = PsxMaterializer.new()
	dressing_materials.receive_spot_shadows = true
	dressing_materials.fog_distance_scale = fog_distance_scale
	dressing_materials.apply_to(_dressing)
	_lot_sheet.set_unit(bay.get_index() + 1, unit)
	_update_details()
	_player.set_noclip(false)
	_player.allow_preview_sprint = false
	_awaiting_approach = true
	_door.stage(bay, _player)


func _on_door_opened() -> void:
	# A player can walk away during the cut. Only start their clock once they're in the strip.
	_door_open = true
	_awaiting_approach = true


func _start_peek() -> void:
	_build_strip(auction_bays[_index])
	_player.force_flashlight(true)
	_clock.start(float(_timing["peek_seconds"]))
	_update_timer()
	_timer_label.show()


func _finish_peek() -> void:
	_clock.stop()
	_timer_label.hide()
	_player.force_flashlight(false)
	_release_strip()
	auction_bays[_index].set_entry_open(true)
	_finished = true
	peek_finished.emit(units[_index])


func _update_timer() -> void:
	var seconds: int = ceili(_clock.time_left)
	if seconds != _seconds_displayed:
		_seconds_displayed = seconds
		_timer_label.text = tr("PEEK_TIMER") % seconds


func _build_strip(bay: GravelHillBay) -> void:
	var depth: float = _timing["door_sequence"]["peek_strip_depth"]
	_strip = StaticBody3D.new()
	_strip.name = "PeekStrip"
	bay.add_child(_strip)
	# The existing door collider forms the invisible front wall.
	var front: float = bay.door_front()
	const WALL: float = 0.08
	var span: float = depth + WALL * 2.0
	_strip_wall(Vector3(0.24, 1.3, front + depth * 0.5), Vector3(WALL, 2.6, span))
	_strip_wall(Vector3(2.76, 1.3, front + depth * 0.5), Vector3(WALL, 2.6, span))
	_strip_wall(Vector3(1.50, 1.3, front + depth + WALL * 0.5), Vector3(2.60, 2.6, WALL))


func _strip_wall(center: Vector3, extent: Vector3) -> void:
	var barrier: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = extent
	barrier.shape = box
	barrier.position = center
	_strip.add_child(barrier)


func _clear_peek() -> void:
	_clock.stop()
	_timer_label.hide()
	_player.force_flashlight(false)
	_awaiting_approach = false
	_door_open = false
	_door.cancel()
	_release_strip()
	if is_instance_valid(_dressing):
		_dressing.get_parent().remove_child(_dressing)
		_dressing.queue_free()
		_dressing = null


func _release_strip() -> void:
	if is_instance_valid(_strip):
		_strip.get_parent().remove_child(_strip)
		_strip.queue_free()
		_strip = null


func _can_reset_bay() -> bool:
	if not _door_open or not auction_bays[_index].occupies_doorway_or_interior(_player.global_position, _player.body_radius()):
		return true
	_details.text = tr("DEBUG_STEP_OUTSIDE_UNIT")
	_details.show()
	return false


func _attach_debug_ui() -> void:
	Debug.add_menu(_ui_layer, _world_viewport, {
		"DEBUG_NEXT_UNIT": _next_unit,
		"DEBUG_REGENERATE_UNIT": _regenerate,
		"DEBUG_FORCE_CURSED": _toggle_force_cursed,
		"DEBUG_CYCLE_ARCHETYPE": _cycle_archetype,
		"DEBUG_UNIT_DETAILS": _toggle_details,
		"DEBUG_SKIP_PEEK": _skip_peek,
		"DEBUG_FACILITY_ARRIVAL": _free_view.bind(_arrival),
		"DEBUG_FACILITY_GATE": _free_view.bind(_gate_view),
		"DEBUG_PSX_BACK": SceneRouter.return_to_title,
	}, _set_debug_open)


func _set_debug_open(open: bool) -> void:
	_debug_open = open
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
	_player.set_controls_blocked(open)
	_hud.visible = not open


func _skip_peek() -> void:
	if not _clock.is_stopped():
		_finish_peek()


func _next_unit() -> void:
	if (not _finished and not _free_roam) or not _can_reset_bay():
		return
	_index = (_index + 1) % units.size()
	_revision = 0
	_archetype = ""
	_force_cursed = false
	_refresh_unit()


func _regenerate() -> void:
	if not _can_reset_bay():
		return
	_revision += 1
	_refresh_unit()


func _toggle_force_cursed() -> void:
	if not _can_reset_bay():
		return
	_force_cursed = not _force_cursed
	_refresh_unit()


func _cycle_archetype() -> void:
	if not _can_reset_bay():
		return
	var archetypes: Array = Data.table("unit_archetypes")["archetypes"].keys()
	_archetype = archetypes[(archetypes.find(units[_index].archetype) + 1) % archetypes.size()]
	_refresh_unit()


func _refresh_unit() -> void:
	units[_index] = _generator.generate(_seed, _week, _day, _index, {
		"revision": _revision,
		"archetype": _archetype,
		"force_cursed": _force_cursed,
	})
	_open_current()


func _toggle_details() -> void:
	_show_details = not _show_details
	_update_details()


func _update_details() -> void:
	var unit: UnitData = units[_index]
	_details.text = tr("DEBUG_UNIT_APPRAISAL") % [
		unit.true_value, tr("DEBUG_CURSE_YES" if unit.has_cursed else "DEBUG_CURSE_NO"), unit.archetype,
	]
	_details.visible = _show_details


func _free_view(marker: Marker3D) -> void:
	_clear_peek()
	_free_roam = true
	_lot_sheet.hide()
	_player.freeze_movement(false)
	_player.allow_preview_sprint = true
	_player.teleport_to(marker.global_transform)
