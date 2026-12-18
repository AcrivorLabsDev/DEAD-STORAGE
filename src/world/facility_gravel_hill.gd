class_name FacilityGravelHill
extends GamePresentation
## Presents the closed Gravel Hill lot and prepares each day's auction bays.

@export_range(0.1, 1.0, 0.05) var fog_distance_scale: float = 0.35

var auction_bays: Array[Node3D] = []
var units: Array[UnitData] = []

@onready var _hud: InteractionHud = %InteractionHud
@onready var _player: StoragePlayer = _world_art.get_node("%Player")
@onready var _bays: Node3D = _world_art.get_node("%Bays")
@onready var _arrival: Marker3D = _world_art.get_node("%Arrival")
@onready var _gate_view: Marker3D = _world_art.get_node("%GateView")


func _ready() -> void:
	_materializer.receive_spot_shadows = true
	_materializer.fog_distance_scale = fog_distance_scale
	super._ready()
	# The free-roam preview uses sprint while the auction sequence is pending.
	_player.allow_preview_sprint = true
	_player.interactor.prompt_changed.connect(_hud.set_prompt)
	_player.interactor.hold_progressed.connect(_hud.set_hold_progress)
	_player.carrying_changed.connect(_hud.set_carrying)
	_player.equipped_tool_changed.connect(_hud.set_equipped_tool)
	RunState.phase = RunState.Phase.DUSK
	if RunState.seed_code.is_empty():
		Rng.start_run(Rng.make_seed_code())
	prepare_day(RunState.seed_code, RunState.week, RunState.day)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func prepare_day(seed_code: String, week: int, day: int, first_run: bool = false) -> void:
	var tables: Dictionary = {}
	for id: String in UnitGenerator.TABLE_IDS:
		tables[id] = Data.table(id)
	var generator: UnitGenerator = UnitGenerator.new(tables, first_run)
	auction_bays.clear()
	units.clear()
	# Alternate the two groups of three so both halves of the row see use.
	var first_bay: int = ((week + day) % 2) * 3
	for index: int in generator.units_per_day(day):
		auction_bays.append(_bays.get_child(first_bay + index) as Node3D)
		units.append(generator.generate(seed_code, week, day, index))


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_player.add_mouse_look(event.screen_relative)


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _attach_debug_ui() -> void:
	Debug.add_menu(_ui_layer, _world_viewport, {
		"DEBUG_FACILITY_ARRIVAL": _go_to_arrival,
		"DEBUG_FACILITY_GATE": _go_to_gate,
		"DEBUG_PSX_BACK": SceneRouter.return_to_title,
	}, _set_debug_open)


func _set_debug_open(open: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
	_player.set_controls_blocked(open)
	_hud.visible = not open


func _go_to_arrival() -> void:
	_player.teleport_to(_arrival.global_transform)


func _go_to_gate() -> void:
	_player.teleport_to(_gate_view.global_transform)
