class_name Backroom
extends GamePresentation
## Runs the evening workshop and hands its inventory forward to the next auction.

const SEALED_BOX: PackedScene = preload("res://src/backroom/delivery_box.tscn")
const NORMAL_TABLE: String = "items_normal"
const CURSED_TABLE: String = "cursed_items"
const BOX_STACK_STEP: float = 0.32

var zones: ZoneMap
var _tuning: Dictionary
var _normal_catalog: Dictionary
var _cursed_catalog: Dictionary
var _serial: int
var _debug_revision: int
var _debug_open: bool
var _debug_menu: Control
var _generator: UnitGenerator
var _pallet_slots: Array[Marker3D] = []
var _pallet_boxes: Dictionary[BackroomProp, int] = {}
var _overflow_stacks: Array[Array] = []
var _pending_items: Array[ItemData] = []
var _bench_item: BackroomProp
var _inspected: BackroomProp
var _stations: Dictionary[StringName, BackroomStation] = {}
var _burn_confirmation: BackroomProp
var _flicker: Tween
var _receipt: Tween
var _clocked_out: bool
var _ambient_energy: float
var _tube_energy: float
var _room_environment: Environment

@onready var _player: StoragePlayer = _world_art.get_node("%Player")
@onready var _overhead: SpotLight3D = _world_art.get_node("%Overhead")
@onready var _rear_fill: OmniLight3D = _world_art.get_node("%RearFill")
@onready var _shelf_light: SpotLight3D = _world_art.get_node("%ShelfLight")
@onready var _breaker: Interactable = _world_art.get_node("%ResetTargetAction")
@onready var _clock: Interactable = _world_art.get_node("%ClockTargetAction")
@onready var _incinerator_retrieve: Interactable = _world_art.get_node("%IncineratorRetrieve")
@onready var _payout: Label3D = _world_art.get_node("%ChutePayout")
@onready var _pallet: Node3D = _world_art.get_node("%PalletSlots")
@onready var _overflow: Node3D = _world_art.get_node("%OverflowSlots")
@onready var _props: Node3D = _world_art.get_node("%Props")
@onready var _box_snap: SnapPoint = _world_art.get_node("%BenchBoxSnap")
@onready var _item_slot: Marker3D = _world_art.get_node("%BenchItemSlot")
@onready var _open_box: Node3D = _world_art.get_node("%OpenBox")
@onready var _cutter: Node3D = _world_art.get_node("%PLACEHOLDER_BoxCutter")
@onready var _cutter_rest: Marker3D = _world_art.get_node("%CutterRest")
@onready var _cutter_start: Marker3D = _world_art.get_node("%CutterStart")
@onready var _subtitles: GameSubtitles = %Subtitles
@onready var _hud: InteractionHud = %InteractionHud
@onready var _evening: Label = %Evening
@onready var _cash: Label = %Cash
@onready var _inspect: BackroomInspect = %Inspect


func _ready() -> void:
	if RunState.phase == RunState.Phase.MAIN_MENU:
		RunState.phase = RunState.Phase.EVENING
	_tuning = Data.table("backroom_zones")
	zones = ZoneMap.new(_tuning)
	_normal_catalog = Data.table(NORMAL_TABLE)["items"]
	_cursed_catalog = Data.table(CURSED_TABLE)["items"]
	for node: Node in _pallet.get_children():
		_pallet_slots.append(node as Marker3D)
	for marker: Node in _overflow.get_children():
		_overflow_stacks.append([])
	_materializer.receive_spot_shadows = true
	super._ready()
	_setup_stations()
	_subtitles.camera = _player.camera
	_box_snap.placement = _world_art.get_node("%BoxSlot") as Marker3D
	_box_snap.preview = _world_art.get_node("%Preview") as MeshInstance3D
	_box_snap.accepts = _can_place_box
	_player.interactor.prompt_changed.connect(_hud.set_prompt)
	_player.interactor.prompt_changed.connect(_check_burn_focus)
	_player.interactor.hold_progressed.connect(_hud.set_hold_progress)
	_player.interactor.hold_progressed.connect(_show_cut_progress)
	_player.carrying_changed.connect(_hud.set_carrying)
	_player.carrying_changed.connect(_update_incinerator_retrieve)
	_player.equipped_tool_changed.connect(_hud.set_equipped_tool)
	_player.flashlight_changed.connect(_set_overhead_shadows)
	_hud.input_device_changed.connect(_inspect.set_input_device)
	_inspect.closed.connect(_finish_inspect)
	RunState.cash_changed.connect(_set_cash)
	_evening.text = tr("BACKROOM_WEEK_DAY") % [RunState.week, RunState.day]
	_set_cash(RunState.cash)
	_restore_inventory()
	for unit: UnitData in RunState.won_units:
		for data: BoxData in unit.boxes:
			_deliver_box(data, unit.unit_number)
	Audio.play_loop(&"ambience/backroom_tone", self)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _input(event: InputEvent) -> void:
	if _debug_open or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if is_instance_valid(_inspected):
		# Keep the selected item's controls local while allowing the development overlay.
		if not event.is_action_pressed(&"debug_menu"):
			_inspect.handle_input(event)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		_player.add_mouse_look(event.screen_relative)


func _set_overhead_shadows(flashlight_lit: bool) -> void:
	_overhead.shadow_enabled = not flashlight_lit


func _set_cash(amount: int) -> void:
	_cash.text = tr("BACKROOM_CASH") % amount


func _next_id() -> StringName:
	_serial += 1
	return StringName("%s-%03d" % [RunState.day, _serial])


func _deliver_box(data: BoxData, unit_number: int) -> BackroomProp:
	var body: RigidBody3D = SEALED_BOX.instantiate() as RigidBody3D
	var prop: BackroomProp = body.get_node("Carryable") as BackroomProp
	prop.inventory_id = _next_id()
	prop.box_data = data
	prop.unit_number = unit_number
	prop.bench_snap = _box_snap
	prop.cut_seconds = float(_tuning["open_hold_seconds"])
	var label: Label3D = body.get_node("UnitNumber") as Label3D
	label.text = tr("LOT_SHEET_UNIT") % unit_number if unit_number > 0 else tr("BACKROOM_DEBUG_BOX")
	var zone: StringName = &"overflow"
	for index: int in _pallet_slots.size():
		if index in _pallet_boxes.values():
			continue
		_pallet_boxes[prop] = index
		body.position = _props.to_local(_pallet_slots[index].global_position)
		zone = &"pallet"
		break
	if zone == &"overflow":
		body.position = _props.to_local(_stack_box(prop))
	zones.move(prop.inventory_id, zone)
	_props.add_child(body)
	_materializer.apply_to(body)
	prop.lifted.connect(_on_lifted)
	prop.released.connect(_on_released)
	prop.cut_requested.connect(_open_delivery)
	return prop


func _stack_box(prop: BackroomProp) -> Vector3:
	var column: int = 0
	for candidate: int in range(1, _overflow_stacks.size()):
		if _overflow_stacks[candidate].size() < _overflow_stacks[column].size():
			column = candidate
	var stack: Array = _overflow_stacks[column]
	if not stack.is_empty():
		var covered: BackroomProp = stack.back()
		covered.accessible = false
	var marker: Marker3D = _overflow.get_child(column) as Marker3D
	var spot: Vector3 = marker.global_position + Vector3.UP * BOX_STACK_STEP * stack.size()
	stack.append(prop)
	return spot


func _on_lifted(prop: BackroomProp) -> void:
	var station: BackroomStation = _stations.get(zones.zone_of(prop.inventory_id))
	if station != null:
		station.release_slot(prop)
	if _burn_confirmation == prop:
		_cancel_burn()
	zones.move(prop.inventory_id, &"carried")
	_pallet_boxes.erase(prop)
	for stack: Array in _overflow_stacks:
		if not stack.is_empty() and stack.back() == prop:
			stack.pop_back()
			if not stack.is_empty():
				var uncovered: BackroomProp = stack.back()
				uncovered.accessible = true
			break
	if prop == _bench_item:
		_bench_item = null
		_reveal_next_item.call_deferred()


func _on_released(prop: BackroomProp) -> void:
	var station: BackroomStation = prop.snap_point() as BackroomStation
	if station != null:
		zones.move(prop.inventory_id, station.zone_id)
		match station.zone_id:
			&"chute":
				_liquidate(prop, station)
			&"incinerator":
				Audio.play_cued(&"sfx/backroom/incinerator_door", &"BACKROOM_LOAD_SOUND", station.placement)
		return
	var zone: StringName = &"bench_box" if prop.is_on_snap(_box_snap) else &"floor"
	zones.move(prop.inventory_id, zone)


func _can_place_box(item: Carryable) -> bool:
	return item is BackroomProp and item.box_data != null and _bench_item == null and _pending_items.is_empty()


func _show_cut_progress(fraction: float) -> void:
	if fraction <= 0.0:
		_cutter.global_position = _cutter_rest.global_position
		return
	var target: BackroomProp = _player.interactor.target as BackroomProp
	if target != null and target.box_data != null and target.is_on_snap(_box_snap):
		_cutter.global_position = _cutter_start.global_position + Vector3.RIGHT * fraction * 0.32


func _open_delivery(prop: BackroomProp) -> void:
	if not prop.is_on_snap(_box_snap) or _bench_item != null or not _pending_items.is_empty():
		return
	_pending_items = prop.box_data.reveal(_normal_catalog, _cursed_catalog)
	_player.interactor.set_focus(null)
	_dispose(prop)
	_open_box.show()
	Audio.play_cued(&"sfx/handling/box_rummage", &"BACKROOM_CUT_SUBTITLE", _item_slot)
	_reveal_next_item.call_deferred()


func _reveal_next_item() -> void:
	if _pending_items.is_empty():
		_open_box.hide()
		return
	_bench_item = _spawn_item(_pending_items.pop_front(), _item_slot.global_position)
	zones.move(_bench_item.inventory_id, &"bench_item")


func _spawn_item(data: ItemData, world_position: Vector3) -> BackroomProp:
	var body: RigidBody3D = RigidBody3D.new()
	body.freeze = true
	body.position = _props.to_local(world_position)
	var model: BackroomItemModel = BackroomItemModel.new()
	# Large pieces in the current stub catalog need to fit through the workbench workflow.
	model.fit(data.asset_path, 0.16, 0.52, false)
	body.add_child(model)
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = model.dimensions.max(Vector3(0.10, 0.07, 0.10))
	shape.position.y = box.size.y * 0.5
	shape.shape = box
	body.add_child(shape)
	var prop: BackroomProp = BackroomProp.new()
	prop.name = "Carryable"
	prop.inventory_id = _next_id()
	prop.item_data = data
	prop.visuals = model
	prop.shape = shape
	prop.prompt_key = &"BACKROOM_INSPECT"
	prop.drop_prompt_key = &"BACKROOM_DROP_ITEM"
	body.add_child(prop)
	_props.add_child(body)
	_materializer.apply_to(body)
	prop.lifted.connect(_on_lifted)
	prop.released.connect(_on_released)
	prop.inspect_requested.connect(_begin_inspect)
	return prop


func _begin_inspect(prop: BackroomProp) -> void:
	_inspected = prop
	_player.set_controls_blocked(true)
	_hud.hide()
	_inspect.show_item(prop.item_data)


func _finish_inspect(take_item: bool) -> void:
	var prop: BackroomProp = _inspected
	_inspected = null
	_inspect.clear_item()
	if take_item and is_instance_valid(prop):
		prop.take_inspected(_player)
	_player.set_controls_blocked(_debug_open)
	_hud.visible = not _debug_open


func _attach_debug_ui() -> void:
	_debug_menu = Debug.add_menu(_ui_layer, _world_viewport, {
		"DEBUG_BACKROOM_CASH": _give_cash,
		"DEBUG_BACKROOM_ZONES": _list_zones,
		"DEBUG_BACKROOM_LIGHTS": _toggle_all_lights,
		"DEBUG_BACKROOM_TRIP": _trip_breaker,
	}, _set_debug_open)
	if _debug_menu != null:
		var tables: Dictionary = {}
		for table_id: String in UnitGenerator.TABLE_IDS:
			tables[table_id] = Data.table(table_id)
		_generator = UnitGenerator.new(tables)
		_debug_menu.call(&"add_choice_action", "DEBUG_BACKROOM_SPAWN", tables["unit_archetypes"]["archetypes"].keys(), _spawn_debug_box)


func _set_debug_open(open: bool) -> void:
	_debug_open = open
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
	_player.set_controls_blocked(open or is_instance_valid(_inspected))
	_hud.visible = not open and not is_instance_valid(_inspected)


func _give_cash() -> void:
	RunState.change_cash(1000, &"debug_backroom_cash")


func _spawn_debug_box(archetype: String) -> void:
	_debug_revision += 1
	var unit: UnitData = _generator.generate(RunState.seed_code, RunState.week, RunState.day, 0, {
		"archetype": archetype,
		"revision": _debug_revision,
	})
	if unit != null and not unit.boxes.is_empty():
		_deliver_box(unit.boxes[0], 0)


func _list_zones() -> void:
	var labels: Dictionary[StringName, String] = {}
	for child: Node in _props.get_children():
		var prop: BackroomProp = child.get_node_or_null("Carryable") as BackroomProp
		if prop == null:
			continue
		var label: String = tr(prop.item_data.name_key()) if prop.item_data != null else (
			(child.get_node("UnitNumber") as Label3D).text
		)
		labels[prop.inventory_id] = "%s [%s]" % [label, prop.inventory_id]
	for zone_id: StringName in zones.zone_ids():
		var contents: PackedStringArray = []
		for inventory_id: StringName in zones.contents(zone_id):
			contents.append(labels.get(inventory_id, String(inventory_id)))
		print("%s (%s): %s" % [zone_id, ", ".join(zones.properties(zone_id)), ", ".join(contents)])
	_debug_menu.call(&"show_status", tr("DEBUG_BACKROOM_ZONE_STATUS"))


func _setup_stations() -> void:
	for node: Node in _world_art.find_children("Action", "Node", true, false):
		var station: BackroomStation = node as BackroomStation
		if station != null:
			station.zones = zones
			_stations[station.zone_id] = station
	var incinerator: BackroomStation = _stations[&"incinerator"]
	incinerator.process_loaded = _burn_loaded
	incinerator.process_key = &"BACKROOM_BURN"
	incinerator.process_hold_seconds = float(_tuning["burn_hold_seconds"])
	_incinerator_retrieve.interacted.connect(_retrieve_incinerator)
	var switch: Interactable = _world_art.get_node("%SwitchTargetAction")
	switch.interacted.connect(_toggle_overhead)
	var lamp: Interactable = _world_art.get_node("%LampTargetAction")
	lamp.interacted.connect(_toggle_lamp)
	_breaker.hold_seconds = float(_tuning["breaker_hold_seconds"])
	_breaker.interacted.connect(_reset_breaker)
	_clock.hold_seconds = float(_tuning["clock_hold_seconds"])
	_clock.interacted.connect(_punch_out)
	var environment_node: WorldEnvironment = _world_art.get_node("%Environment")
	_room_environment = environment_node.environment.duplicate() as Environment
	environment_node.environment = _room_environment
	_ambient_energy = _room_environment.ambient_light_energy
	_tube_energy = _overhead.light_energy
	_sync_lights()


func _liquidate(prop: BackroomProp, chute: BackroomStation) -> void:
	chute.release_slot(prop)
	if prop.item_data.cursed:
		var pose: Transform3D = chute.placement.global_transform
		pose.origin += Vector3(0.0, 0.28, 0.66)
		prop.release_at(pose)
		prop.body.linear_velocity = Vector3(0.0, 1.0, 1.6)
		Audio.play_cued(&"sfx/backroom/chute_flap", &"BACKROOM_CHUTE_REJECTED", chute.placement)
		return
	var payout: int = prop.item_data.liquidation_value
	_dispose(prop)
	RunState.change_cash(payout, &"chute_sale")
	Audio.play_cued(&"sfx/backroom/chute_slide", &"", chute.placement)
	Audio.play_cued(&"ui/paper", &"BACKROOM_CHUTE_RECEIPT", chute.placement)
	_show_receipt(payout)


func _show_receipt(payout: int) -> void:
	if _receipt != null:
		_receipt.kill()
	_payout.text = tr("BACKROOM_CHUTE_PAYOUT") % payout
	_payout.modulate.a = 1.0
	_payout.position.y = 1.12
	_payout.show()
	_receipt = create_tween().set_parallel()
	_receipt.tween_property(_payout, "position:y", 1.29, 1.8)
	_receipt.tween_property(_payout, "modulate:a", 0.0, 0.35).set_delay(1.45)
	_receipt.chain().tween_callback(_payout.hide)


func _update_incinerator_retrieve(carried: Carryable) -> void:
	var incinerator: BackroomStation = _stations[&"incinerator"]
	_incinerator_retrieve.enabled = carried == null and incinerator.loaded_item() != null


func _retrieve_incinerator(actor: Node) -> void:
	var incinerator: BackroomStation = _stations[&"incinerator"]
	var prop: BackroomProp = incinerator.loaded_item()
	if prop != null:
		prop.activate(actor)


func _burn_loaded(prop: BackroomProp) -> void:
	var value: int = prop.box_data.normal_value() if prop.box_data != null else maxi(
		prop.item_data.liquidation_value, prop.item_data.collector_base_price
	)
	var incinerator: BackroomStation = _stations[&"incinerator"]
	if value >= int(_tuning["burn_confirmation_value"]) and _burn_confirmation != prop:
		_burn_confirmation = prop
		incinerator.process_key = &"BACKROOM_BURN_CONFIRM"
		return
	_cancel_burn()
	incinerator.release_slot(prop)
	_incinerator_retrieve.enabled = false
	_dispose(prop)
	Audio.play_cued(&"sfx/backroom/incinerator_ignite", &"BACKROOM_BURN_SOUND", incinerator.slots[0])


func _check_burn_focus(key: StringName, _hold: bool) -> void:
	if _burn_confirmation != null and key not in [&"BACKROOM_BURN", &"BACKROOM_BURN_CONFIRM"]:
		_cancel_burn()


func _cancel_burn() -> void:
	_burn_confirmation = null
	(_stations[&"incinerator"] as BackroomStation).process_key = &"BACKROOM_BURN"


func _dispose(prop: BackroomProp) -> void:
	zones.remove(prop.inventory_id)
	prop.enabled = false
	prop.body.hide()
	prop.body.set_deferred(&"collision_layer", 0)
	prop.body.queue_free()


func _toggle_overhead(_actor: Node) -> void:
	zones.set_light_on(&"overhead", not zones.light_is_switched_on(&"overhead"))
	Audio.play_one_shot(&"sfx/backroom/light_switch")
	_sync_lights(true)


func _toggle_lamp(_actor: Node) -> void:
	zones.set_light_on(&"shelf_a_lamp", not zones.light_is_switched_on(&"shelf_a_lamp"))
	Audio.play_one_shot(&"sfx/backroom/light_switch")
	_sync_lights()


func _toggle_all_lights() -> void:
	zones.toggle_all_lights()
	_sync_lights(true)


func _trip_breaker() -> void:
	if not zones.power_on:
		return
	zones.power_on = false
	Audio.play_cued(&"sfx/backroom/breaker_trip", &"BACKROOM_BREAKER_TRIPPED", _breaker.get_parent() as Node3D)
	_sync_lights()


func _reset_breaker(_actor: Node) -> void:
	if zones.power_on:
		return
	zones.power_on = true
	Audio.play_cued(&"sfx/backroom/breaker_reset", &"BACKROOM_BREAKER_RESTORED", _breaker.get_parent() as Node3D)
	_sync_lights(true)


func _sync_lights(flicker_on_start: bool = false) -> void:
	var overhead_lit: bool = zones.light_is_lit(&"overhead")
	var turning_on: bool = overhead_lit and not _overhead.visible
	if _flicker != null and (not overhead_lit or turning_on):
		_flicker.kill()
		_overhead.light_energy = _tube_energy
	_overhead.visible = overhead_lit
	_rear_fill.visible = overhead_lit
	_shelf_light.visible = zones.light_is_lit(&"shelf_a_lamp")
	_room_environment.ambient_light_energy = _ambient_energy if overhead_lit else 0.045
	_breaker.enabled = not zones.power_on
	if flicker_on_start and turning_on:
		_flicker = create_tween()
		_overhead.light_energy = _tube_energy * 0.25
		_flicker.tween_property(_overhead, "light_energy", _tube_energy, 0.045)
		_flicker.tween_property(_overhead, "light_energy", _tube_energy * 0.10, 0.055)
		_flicker.tween_property(_overhead, "light_energy", _tube_energy, 0.085)


func _punch_out(_actor: Node) -> void:
	if _clocked_out or SceneRouter.go_to_phase(RunState.Phase.DAY_SUMMARY) != OK:
		return
	_clocked_out = true
	RunState.backroom_inventory = _capture_inventory()
	RunState.won_units.clear()
	_player.set_controls_blocked(true)
	Audio.play_one_shot(&"sfx/backroom/punch_clock")


func _capture_inventory() -> Dictionary:
	var boxes: Array[Dictionary] = []
	var items: Array[Dictionary] = []
	var bench: Array[Dictionary] = []
	for body: Node in _props.get_children():
		var prop: BackroomProp = body.get_node_or_null("Carryable") as BackroomProp
		if prop == null or not prop.enabled or body.is_queued_for_deletion():
			continue
		if prop.box_data != null:
			boxes.append({"box": prop.box_data.to_dict(), "unit_number": prop.unit_number})
		elif prop == _bench_item:
			bench.append(prop.item_data.to_dict())
		else:
			var zone_id: StringName = zones.zone_of(prop.inventory_id)
			var spot: Vector3 = prop.body.global_position
			if zone_id == &"carried":
				zone_id = &"floor"
				spot = _player.global_position + Vector3.UP * 0.03
			items.append({"item": prop.item_data.to_dict(), "zone": String(zone_id),
				"position": [spot.x, spot.y, spot.z]})
	for item: ItemData in _pending_items:
		bench.append(item.to_dict())
	return {"boxes": boxes, "items": items, "bench": bench}


func _restore_inventory() -> void:
	var inventory: Dictionary = RunState.backroom_inventory
	for entry: Dictionary in inventory.get("boxes", []):
		_deliver_box(BoxData.from_dict(entry["box"]), int(entry["unit_number"]))
	for entry: Dictionary in inventory.get("items", []):
		var point: Array = entry["position"]
		var prop: BackroomProp = _spawn_item(ItemData.from_dict(entry["item"]), Vector3(point[0], point[1], point[2]))
		var station: BackroomStation = _stations.get(StringName(entry["zone"]))
		if station != null and zones.capacity_left(station.zone_id) != 0:
			station.place(prop)
		else:
			prop.body.freeze = false
			zones.move(prop.inventory_id, &"floor")
	for fields: Dictionary in inventory.get("bench", []):
		_pending_items.append(ItemData.from_dict(fields))
	if not _pending_items.is_empty():
		_open_box.show()
		_reveal_next_item()
