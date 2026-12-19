class_name FacilityGravelHill
extends GamePresentation
## Stages each Gravel Hill lot from the door peek through its auction result.

const RIVAL_SPOTS: Array[Vector3] = [
	Vector3(-1.46, 0.03, 1.35), Vector3(-0.13, 0.03, 1.78), Vector3(4.55, 0.03, 1.38),
]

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
var _result_left: float
var _travelling: bool
var _pass_armed: bool
var _pass_time: float
var _show_valuations: bool
var _auction_timing: Dictionary
var _auction: AuctionDay = AuctionDay.new()
var _rivals: Dictionary[StringName, AuctionRival] = {}
var _seated_rivals: Array[StringName] = []
var _bark_rng: RandomNumberGenerator
var _previous_barks: Dictionary[StringName, int] = {}
var _valuations: Label
var _travel_cover: ColorRect
var _awaiting_approach: bool
var _door_open: bool
var _seconds_displayed: int = -1
var _door: DoorSequence = DoorSequence.new()
var _clock: Timer = Timer.new()
var _strip: StaticBody3D
var _dressing: UnitDressing

@onready var _hud: InteractionHud = %InteractionHud
@onready var _auction_hud: AuctionHud = %AuctionHud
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
	_player.allow_preview_sprint = true
	_subtitles.camera = _player.camera
	_player.interactor.prompt_changed.connect(_hud.set_prompt)
	_player.interactor.hold_progressed.connect(_hud.set_hold_progress)
	_player.carrying_changed.connect(_hud.set_carrying)
	_player.equipped_tool_changed.connect(_hud.set_equipped_tool)
	_hud.input_device_changed.connect(_auction_hud.set_input_device)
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
		RunState.cash = int(Data.table("economy")["starting_cash"])
		RunState.won_units.clear()
		Rng.start_run(Rng.make_seed_code())
	prepare_day(RunState.seed_code, RunState.week, RunState.day)
	_auction.name = "AuctionDay"
	add_child(_auction)
	_auction.setup(_timing, Data.table("rivals"))
	_auction_timing = _timing["presentation"]
	_auction.event_played.connect(_play_auction_event)
	_auction.lot_settled.connect(_on_lot_settled)
	peek_finished.connect(_on_peek_finished)
	_bark_rng = Rng.stream("auction_barks")
	_build_cast()
	_build_travel_cover()
	_build_valuation_display()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not units.is_empty():
		_open_current()
		var bay: GravelHillBay = auction_bays[0]
		var arrival: Transform3D = bay.threshold.global_transform
		var approach_depth: float = _timing["door_sequence"]["approach_depth"]
		var distance: float = maxf(_auction_timing["spawn_distance"], approach_depth + 0.3)
		arrival.origin += bay.global_basis.z * (bay.door_front() + distance - bay.threshold.position.z)
		_player.teleport_to(arrival)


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
	if _travelling:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_player.add_mouse_look(event.screen_relative)
	if event.is_action_pressed(&"clipboard", false, true) and not _debug_open and not Debug.clean_view and not units.is_empty():
		_lot_sheet.visible = not _lot_sheet.visible
		if _lot_sheet.visible:
			Audio.play_one_shot(&"ui/paper", 2)
		get_viewport().set_input_as_handled()
	if _auction.active and not _debug_open:
		if event.is_action_pressed(&"bid", false, true):
			_auction.bid()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(&"pass_unit", false, true):
			_pass_armed = true
			get_viewport().set_input_as_handled()
		elif event.is_action_released(&"pass_unit", true):
			_reset_pass()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED and is_node_ready():
		_reset_pass()


func _process(delta: float) -> void:
	super._process(delta)
	if not _clock.is_stopped():
		_update_timer()
	if _debug_open:
		return
	if _auction.active:
		_update_pass(delta)
		_auction.advance(delta)
	elif _result_left > 0.0:
		_result_left = maxf(0.0, _result_left - delta)
		if is_zero_approx(_result_left):
			_advance_day()


func _physics_process(_delta: float) -> void:
	if _debug_open or _travelling or not _awaiting_approach:
		return
	var bay: GravelHillBay = auction_bays[_index]
	var timing: Dictionary = _timing["door_sequence"]
	if _door_open:
		if bay.in_peek_strip(_player.global_position, float(timing["peek_strip_depth"]), _player.body_radius()):
			_awaiting_approach = false
			_start_peek()
	elif bay.in_approach_zone(_player.global_position, float(timing["approach_depth"])):
		_awaiting_approach = false
		_player.equip_lit_flashlight()
		_auction_hud.hide()
		_door.begin(timing)


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _open_current() -> void:
	_clear_peek()
	_result_left = 0.0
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
	_awaiting_approach = true
	_door.stage(bay, _player, _auction_timing["cast_walk_speed"])
	var unit_number: int = bay.get_index() + 1
	_auction.stage(unit, StringName("%d-%d-gravel_hill-%02d" % [_week, _day, unit_number]), unit_number)
	_stage_cast(bay)
	_auction_hud.travel_to(bay.get_index() + 1)
	_update_valuations()


func _on_door_opened() -> void:
	# A player can walk away during the cut. Only start their clock once they're in the strip.
	_door_open = true
	_awaiting_approach = true


func _start_peek() -> void:
	_build_strip(auction_bays[_index])
	_clock.start(float(_timing["peek_seconds"]))
	_update_timer()
	_timer_label.show()
	_move_cast_to_peek(auction_bays[_index])


func _finish_peek() -> void:
	_clock.stop()
	_timer_label.hide()
	_release_strip()
	_lot_sheet.hide()
	_stage_cast(auction_bays[_index])
	_door.face_auction()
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
	_player.set_auction_paddle(false)
	_auction.cancel()
	_reset_pass()
	_clock.stop()
	_timer_label.hide()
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
	var menu: Control = Debug.add_menu(_ui_layer, _world_viewport, {
		"DEBUG_NEXT_UNIT": _next_unit,
		"DEBUG_REGENERATE_UNIT": _regenerate,
		"DEBUG_FORCE_CURSED": _toggle_force_cursed,
		"DEBUG_CYCLE_ARCHETYPE": _cycle_archetype,
		"DEBUG_UNIT_DETAILS": _toggle_details,
		"DEBUG_SKIP_PEEK": _skip_peek,
		"DEBUG_AUCTION_VALUES": _toggle_valuations,
		"DEBUG_AUCTION_FORCE_WIN": _auction.debug_settle.bind(true),
		"DEBUG_AUCTION_SKIP_SOLD": _auction.debug_settle.bind(false),
		"DEBUG_FACILITY_ARRIVAL": _free_view.bind(_arrival),
		"DEBUG_FACILITY_GATE": _free_view.bind(_gate_view),
		"DEBUG_PSX_BACK": SceneRouter.return_to_title,
	}, _set_debug_open)
	if menu != null:
		menu.call(&"add_number_action", "DEBUG_AUCTION_CASH", func() -> int: return RunState.cash, _set_auction_cash)


func _set_debug_open(open: bool) -> void:
	_debug_open = open
	_reset_pass()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
	_player.set_controls_blocked(open)
	_hud.visible = not open


func _skip_peek() -> void:
	if not _clock.is_stopped():
		_finish_peek()


func _next_unit() -> void:
	if _auction.active or _result_left > 0.0 or _travelling or not _can_reset_bay():
		return
	_index = (_index + 1) % units.size()
	_revision = 0
	_archetype = ""
	_force_cursed = false
	_refresh_unit()


func _regenerate() -> void:
	if not _can_change_unit():
		return
	_revision += 1
	_refresh_unit()


func _toggle_force_cursed() -> void:
	if not _can_change_unit():
		return
	_force_cursed = not _force_cursed
	_refresh_unit()


func _cycle_archetype() -> void:
	if not _can_change_unit():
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
	if _travelling:
		return
	if not _auction.active and _result_left <= 0.0:
		_release_strip()
		_awaiting_approach = false
		_clock.stop()
		_timer_label.hide()
		_auction_hud.hide()
	_lot_sheet.hide()
	_player.teleport_to(marker.global_transform)


func _can_change_unit() -> bool:
	return not _auction.active and _result_left <= 0.0 and not _travelling and _can_reset_bay()


func _on_peek_finished(_unit: UnitData) -> void:
	_player.set_auction_paddle(true)
	_auction.open_bidding()
	_refresh_auction_hud()


func _update_pass(delta: float) -> void:
	if not _pass_armed:
		return
	if not Input.is_action_pressed(&"pass_unit", true) or _auction.model.player_passed:
		_reset_pass()
		return
	_pass_time += delta
	var duration: float = _auction_timing["pass_hold_seconds"]
	if _pass_time >= duration:
		_auction.pass_unit()
		_reset_pass()
	else:
		_auction_hud.set_pass_progress(_pass_time / duration)


func _reset_pass() -> void:
	_pass_armed = false
	_pass_time = 0.0
	_auction_hud.set_pass_progress(0.0)


func _build_cast() -> void:
	var source: Node3D = AuctionActorRig.MOTION_SOURCE.instantiate() as Node3D
	for id: StringName in _auction.profiles:
		var actor: AuctionRival = AuctionRival.new()
		actor.name = String(id).capitalize()
		_world_art.add_child(actor)
		var scene: PackedScene = load(_auction.profiles[id]["model_path"]) as PackedScene
		actor.setup(scene, source)
		actor.first_step = _rivals.size() % 2
		actor.equip_paddle(id == &"hollis")
		actor.hide()
		_materializer.apply_to(actor)
		_rivals[id] = actor
	source.free()


func _stage_cast(bay: GravelHillBay) -> void:
	var index: int = 0
	for id: StringName in _rivals:
		_rivals[id].stage(bay.to_global(RIVAL_SPOTS[index]), bay.threshold.global_position, _auction_timing["cast_walk_speed"], id in _seated_rivals)
		index += 1


func _move_cast_to_peek(bay: GravelHillBay) -> void:
	var front: float = bay.door_front()
	var back: float = front + float(_timing["door_sequence"]["peek_strip_depth"])
	# Everyone looks through the actual doorway from behind the player lane.
	# The middle bidder stands farther back to leave room for the front two.
	var spots: Array[Vector3] = [
		Vector3(0.57, 0.03, back + 0.69),
		Vector3(1.48, 0.03, back + 0.98),
		Vector3(2.40, 0.03, back + 0.69),
	]
	var sightlines: Array[Vector3] = [
		Vector3(0.82, 0.03, -1.78), Vector3(1.77, 0.03, -1.78), Vector3(2.08, 0.03, -1.78),
	]
	for index: int in _auction.brains.size():
		var brain: RivalBrain = _auction.brains[index]
		_rivals[brain.id].move_to(bay.to_global(spots[index]), bay.to_global(sightlines[index]),
			_auction_timing["cast_walk_speed"], brain.take_peek_tell())


func _play_auction_event(event: Dictionary) -> void:
	var bidder: StringName = event.get("bidder_id", &"")
	match int(event["type"]):
		AuctionModel.Event.BID_PLACED:
			if bidder == AuctionModel.PLAYER_ID:
				_player.raise_bid_paddle(_auction_timing["paddle_bid_seconds"])
			elif _rivals.has(bidder):
				_play_bark(bidder, false)
		AuctionModel.Event.TELL:
			var tell: StringName = event["tell"]
			if tell != &"sit" or bidder not in _seated_rivals:
				_rivals[bidder].tell(tell)
				if tell == &"sit":
					_seated_rivals.append(bidder)
		AuctionModel.Event.STATE_CHANGED:
			_call_countdown(event["state"])
	_refresh_auction_hud()
	_update_valuations()


func _call_countdown(state: AuctionModel.State) -> void:
	if state not in [AuctionModel.State.GOING_ONCE, AuctionModel.State.GOING_TWICE, AuctionModel.State.PASSED]:
		return
	Events.subtitle_started.emit(AuctionHud.STATES[state], &"AUCTION_AUCTIONEER", _auction_timing["caption_seconds"], _door.actor())


func _play_bark(id: StringName, won: bool) -> void:
	var keys: Array = _auction.profiles[id]["bark_keys"]
	var index: int = keys.size() - 1
	if not won:
		# Reserve the last line for settlement and avoid repeating the previous bid bark.
		var previous: int = _previous_barks.get(id, -1)
		index = _bark_rng.randi_range(0, keys.size() - 2 - int(previous >= 0))
		if previous >= 0 and index >= previous:
			index += 1
		_previous_barks[id] = index
	Events.subtitle_started.emit(keys[index], _auction.bidder_key(id), _auction_timing["caption_seconds"], _rivals[id])


func _on_lot_settled(winner: StringName, price: int) -> void:
	_player.set_auction_paddle(false)
	_reset_pass()
	var tag: String = ""
	if winner != &"":
		var winner_name: String = tr(_auction.bidder_key(winner))
		var line: String = tr("AUCTION_SOLD_TO") % [winner_name, price]
		_subtitles.show_caption(line, &"AUCTION_AUCTIONEER", _auction_timing["result_seconds"], _door.actor())
		tag = tr("AUCTION_WINNER_TAG") if winner == AuctionModel.PLAYER_ID else winner_name
		if _rivals.has(winner):
			_play_bark(winner, true)
	auction_bays[_index].seal(tag, _timing["door_sequence"]["open_seconds"])
	_result_left = _auction_timing["result_seconds"]


func _refresh_auction_hud() -> void:
	var model: AuctionModel = _auction.model
	if model != null:
		_auction_hud.update_lot(model, _auction.bidder_key(model.high_bidder))


func _advance_day() -> void:
	if _index + 1 == units.size():
		var transition: Error = SceneRouter.go_to_phase(RunState.Phase.EVENING)
		if transition == ERR_BUSY:
			_result_left = 0.05
		return
	_index += 1
	_revision = 0
	_archetype = ""
	_force_cursed = false
	var bay: GravelHillBay = auction_bays[_index]
	var arrival: Transform3D = bay.threshold.global_transform
	arrival.origin += bay.global_basis.z * (float(_timing["door_sequence"]["approach_depth"]) + 0.3)
	_open_current()
	if _player.global_position.distance_to(arrival.origin) > float(_auction_timing["travel_fade_distance"]):
		_fade_to_bay(arrival)


func _build_travel_cover() -> void:
	_travel_cover = ColorRect.new()
	_travel_cover.color = Color.BLACK
	_travel_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_travel_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_travel_cover.hide()
	_ui_layer.add_child(_travel_cover)


func _fade_to_bay(arrival: Transform3D) -> void:
	_travelling = true
	_player.freeze_look(true)
	_player.freeze_movement(true)
	_travel_cover.modulate.a = 0.0
	_travel_cover.show()
	var half: float = float(_auction_timing["travel_fade_seconds"]) * 0.5
	var fade: Tween = create_tween()
	fade.tween_property(_travel_cover, "modulate:a", 1.0, half)
	fade.tween_callback(_player.teleport_to.bind(arrival))
	fade.tween_property(_travel_cover, "modulate:a", 0.0, half)
	fade.tween_callback(_finish_travel)


func _finish_travel() -> void:
	_travelling = false
	_travel_cover.hide()
	_player.freeze_look(false)
	_player.freeze_movement(false)


func _build_valuation_display() -> void:
	_valuations = Label.new()
	_valuations.position = Vector2(436.0, 26.0)
	_valuations.add_theme_font_size_override(&"font_size", 23)
	_valuations.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_valuations.add_theme_constant_override(&"outline_size", 9)
	_valuations.hide()
	_ui_layer.add_child(_valuations)


func _toggle_valuations() -> void:
	_show_valuations = not _show_valuations
	_update_valuations()


func _update_valuations() -> void:
	if not _show_valuations:
		_valuations.hide()
		return
	var lines: PackedStringArray = []
	for brain: RivalBrain in _auction.brains:
		var balance: int = _auction.rival_balance(brain)
		lines.append(tr("DEBUG_AUCTION_VALUE_LINE") % [tr(_auction.bidder_key(brain.id)), roundi(brain.valuation), floori(brain.bid_cap), balance])
	_valuations.text = "\n".join(lines)
	_valuations.visible = not lines.is_empty()


func _set_auction_cash(amount: int) -> void:
	_auction.debug_set_cash(amount)
	_refresh_auction_hud()
	_update_valuations()
