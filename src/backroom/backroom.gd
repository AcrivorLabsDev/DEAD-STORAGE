class_name Backroom
extends GamePresentation
## Receives won inventory, runs the workbench, and connects workshop controls to the presentation.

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

@onready var _player: StoragePlayer = _world_art.get_node("%Player")
@onready var _overhead: SpotLight3D = _world_art.get_node("%Overhead")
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
	_subtitles.camera = _player.camera
	_box_snap.placement = _world_art.get_node("%BoxSlot") as Marker3D
	_box_snap.preview = _world_art.get_node("%Preview") as MeshInstance3D
	_box_snap.accepts = _can_place_box
	_player.interactor.prompt_changed.connect(_hud.set_prompt)
	_player.interactor.hold_progressed.connect(_hud.set_hold_progress)
	_player.interactor.hold_progressed.connect(_show_cut_progress)
	_player.carrying_changed.connect(_hud.set_carrying)
	_player.equipped_tool_changed.connect(_hud.set_equipped_tool)
	_player.flashlight_changed.connect(_set_overhead_shadows)
	_hud.input_device_changed.connect(_inspect.set_input_device)
	_inspect.closed.connect(_finish_inspect)
	RunState.cash_changed.connect(_set_cash)
	_evening.text = tr("BACKROOM_WEEK_DAY") % [RunState.week, RunState.day]
	_set_cash(RunState.cash)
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
	zones.remove(prop.inventory_id)
	prop.enabled = false
	_player.interactor.set_focus(null)
	prop.body.hide()
	prop.body.set_deferred(&"collision_layer", 0)
	prop.body.queue_free()
	_open_box.show()
	Audio.play_cued(&"sfx/handling/box_rummage", &"BACKROOM_CUT_SUBTITLE", _item_slot)
	_reveal_next_item.call_deferred()


func _reveal_next_item() -> void:
	if _pending_items.is_empty():
		_open_box.hide()
		return
	var data: ItemData = _pending_items.pop_front()
	var body: RigidBody3D = RigidBody3D.new()
	body.freeze = true
	body.position = _props.to_local(_item_slot.global_position)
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
	body.add_child(prop)
	_props.add_child(body)
	_materializer.apply_to(body)
	prop.lifted.connect(_on_lifted)
	prop.released.connect(_on_released)
	prop.inspect_requested.connect(_begin_inspect)
	_bench_item = prop
	zones.move(prop.inventory_id, &"bench_item")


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
