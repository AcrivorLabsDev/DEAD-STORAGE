class_name StoragePlayer
extends CharacterBody3D
## Drives first-person movement, view, flashlight and single-object carrying.

signal carrying_changed(item: Carryable)
signal equipped_tool_changed(tool: StringName)
signal flashlight_changed(lit: bool)

const TOOL_IDS: Array[StringName] = [&"flashlight", &"stethoscope", &"thermal_scanner", &"uv_lamp"]
const TOOL_ACTIONS: Array[StringName] = [&"tool_1", &"tool_2", &"tool_3", &"tool_4"]
const SURFACE_SOUNDS: Dictionary[StringName, StringName] = {
	&"concrete": &"sfx/facility/footstep_concrete",
	&"gravel": &"sfx/facility/footstep_gravel",
	&"metal": &"sfx/facility/footstep_metal",
	&"wood": &"sfx/night/creak_wood",
}

@export var scene_allows_sprint: bool = false
@export var allow_preview_sprint: bool = false
@export var starts_with_flashlight_on: bool = false

var carried: Carryable
var noclip: bool = false
var _tuning: Dictionary
var _move_frozen: bool
var _look_frozen: bool
var _controls_blocked: bool
var _sprint_toggled: bool
var _crouch_toggled: bool
var _crouched: bool
var _mouse_look: Vector2
var _mouse_scale: Vector2
var _stick_scale: Vector2
var _yaw: float
var _pitch: float
var _pitch_limit: float
var _eye_height: float
var _previous_eye_height: float
var _steps: float
var _bob: float
var _bob_enabled: bool
var _shake_scale: float
var _shake_time: float
var _shake_duration: float
var _shake_strength: float
var _turn_sway: Vector2
var _tool_slot: int = 0
var _flashlight_on: bool
var _auction_paddle: bool
var _carry_query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
var _stand_query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
var _world_mask: int

@onready var camera: Camera3D = %Camera
@onready var interactor: PlayerInteractor = %Interactor
@onready var _collision: CollisionShape3D = %BodyShape
@onready var _floor_ray: RayCast3D = %FloorRay
@onready var _hold_point: Marker3D = %HoldPoint
@onready var _lamp: SpotLight3D = %Flashlight
@onready var _view_model: FirstPersonArms = %FirstPersonArms


func _ready() -> void:
	_tuning = Data.table("player")
	_pitch_limit = deg_to_rad(float(_tuning["pitch_limit_degrees"]))
	_yaw = rotation.y
	_pitch = camera.rotation.x
	_eye_height = float(_tuning["standing_eye_height"])
	_previous_eye_height = _eye_height
	_world_mask = collision_mask
	_set_capsule(_eye_height)
	_stand_query.shape = _collision.shape.duplicate() as Shape3D
	_stand_query.exclude = [get_rid()]
	_stand_query.collision_mask = _world_mask
	_carry_query.collision_mask = _world_mask
	_carry_query.margin = 0.006
	_floor_ray.add_exception(self)
	_lamp.spot_angle = float(_tuning["flashlight_cone_degrees"])
	_flashlight_on = starts_with_flashlight_on
	interactor.setup(self, float(_tuning["interaction_range"]), float(_tuning["accessibility_hold_seconds"]))
	Settings.changed.connect(_apply_settings)
	_apply_settings("", "")
	_update_equipment()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED and is_node_ready():
		_cancel_input()


func freeze_movement(enabled: bool) -> void:
	_move_frozen = enabled
	if enabled:
		velocity = Vector3.ZERO
		_sprint_toggled = false


func freeze_look(enabled: bool) -> void:
	_look_frozen = enabled
	if enabled:
		_mouse_look = Vector2.ZERO


func set_controls_blocked(blocked: bool) -> void:
	_controls_blocked = blocked
	if blocked:
		_cancel_input()
		interactor.set_focus(null)


func set_noclip(enabled: bool) -> void:
	noclip = enabled
	collision_mask = 0 if enabled else _world_mask
	velocity = Vector3.ZERO


func body_radius() -> float:
	return (_collision.shape as CapsuleShape3D).radius


func teleport_to(pose: Transform3D) -> void:
	global_transform = pose
	_yaw = rotation.y
	_pitch = 0.0
	velocity = Vector3.ZERO
	reset_physics_interpolation()


func shake(strength: float, duration: float) -> void:
	_shake_duration = maxf(duration, 0.0)
	_shake_time = _shake_duration
	_shake_strength = strength


func add_mouse_look(screen_motion: Vector2) -> void:
	if not _controls_blocked and not _look_frozen and can_process():
		_mouse_look += screen_motion



func _apply_action_presses() -> void:
	if Input.is_action_just_pressed(&"flashlight") and _toggle_flashlight():
		Audio.play_one_shot(&"sfx/tools/flashlight_click")
	if not _move_frozen:
		if Input.is_action_just_pressed(&"crouch", true):
			_crouch_toggled = not _crouch_toggled
		if Input.is_action_just_pressed(&"sprint", true):
			_sprint_toggled = not _sprint_toggled
	if Input.is_action_just_pressed(&"tool_next"):
		_select_tool(posmod(_tool_slot + 1, TOOL_IDS.size()))
	elif Input.is_action_just_pressed(&"tool_prev"):
		_select_tool(posmod(_tool_slot - 1, TOOL_IDS.size()))
	else:
		for index: int in TOOL_ACTIONS.size():
			if Input.is_action_just_pressed(TOOL_ACTIONS[index]):
				_select_tool(index)


func _process(delta: float) -> void:
	var turn: Vector2 = Vector2.ZERO
	if not _controls_blocked and not _look_frozen:
		var stick: Vector2 = Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down")
		turn = _mouse_look * _mouse_scale + stick * _stick_scale * delta
		_yaw = wrapf(_yaw - turn.x, -PI, PI)
		_pitch = clampf(_pitch - turn.y, -_pitch_limit, _pitch_limit)
	_mouse_look = Vector2.ZERO
	_shake_time = maxf(0.0, _shake_time - delta)
	var shake_angle: float = 0.0
	if _shake_time > 0.0:
		shake_angle = sin(_shake_time * 41.0) * _shake_strength * _shake_scale * _shake_time / _shake_duration
	camera.rotation = Vector3(_pitch, _yaw - rotation.y, shake_angle)
	var bob_target: float = 0.0
	if _bob_enabled and is_on_floor() and not noclip and get_real_velocity().length_squared() > 0.04:
		bob_target = sin(_steps * TAU / float(_tuning["footstep_distance"])) * float(_tuning["bob_height"])
	_bob = lerpf(_bob, bob_target, 1.0 - exp(-18.0 * delta))
	camera.position.y = lerpf(_previous_eye_height, _eye_height, Engine.get_physics_interpolation_fraction()) + _bob
	var lag: float = float(_tuning["flashlight_lag_seconds"])
	_turn_sway = (_turn_sway - turn).limit_length(0.25) * exp(-delta / lag)
	_lamp.rotation = Vector3(-_turn_sway.y, -_turn_sway.x, 0.0)
	_view_model.sway(delta, _turn_sway, _bob)


func _physics_process(delta: float) -> void:
	_previous_eye_height = _eye_height
	var movement: Vector2 = Vector2.ZERO
	if not _controls_blocked:
		_apply_action_presses()
	if not _controls_blocked and not _move_frozen:
		movement = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
		_update_stance(delta)
	var input_direction: Vector3 = Vector3(movement.x, 0.0, movement.y)
	if noclip:
		global_position += Basis.from_euler(Vector3(_pitch, _yaw, 0.0)) * input_direction * 4.0 * delta
	else:
		var target: Vector3 = Basis(Vector3.UP, _yaw) * input_direction * move_speed()
		var horizontal: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
		var rate: float = float(_tuning["deceleration"] if movement.is_zero_approx() else _tuning["acceleration"])
		horizontal = horizontal.move_toward(target, rate * delta)
		velocity = Vector3(horizontal.x, velocity.y, horizontal.z)
		if _move_frozen or _controls_blocked:
			velocity.x = 0.0
			velocity.z = 0.0
		if not is_on_floor():
			velocity += get_gravity() * delta
		move_and_slide()
		_update_footsteps(delta)
	if carried != null:
		_update_held_object()
	if _controls_blocked:
		return
	interactor.update_focus()
	if Input.is_action_just_pressed(&"drop", true) and carried != null:
		var snap: SnapPoint = interactor.target as SnapPoint
		if snap != null and snap.use_drop_action:
			snap.activate(self)
		elif can_place(carried.body.global_transform):
			_release_carry()
	else:
		interactor.advance(delta, Input.is_action_just_pressed(&"interact", true), Input.is_action_pressed(&"interact", true))


func move_speed() -> float:
	var heavy: bool = carried != null and carried.weight == Carryable.Weight.HEAVY
	var sprint: bool = _sprint_toggled if Settings.preference("controls", "sprint_mode") == "toggle" else Input.is_action_pressed(&"sprint")
	var speed: float = float(_tuning["walk_speed"])
	if _crouched:
		speed = float(_tuning["crouch_speed"])
	elif sprint and _can_sprint() and not heavy:
		speed = float(_tuning["sprint_speed"])
	if heavy:
		speed *= float(_tuning["heavy_speed_multiplier"])
	return speed


func _can_sprint() -> bool:
	return allow_preview_sprint or (scene_allows_sprint and RunState.allows_sprint())


func take(item: Carryable) -> bool:
	if _auction_paddle or carried != null or not item.pick_up(self):
		return false
	carried = item
	_carry_query.shape = item.shape.shape
	_carry_query.exclude = [get_rid(), item.body.get_rid()]
	_update_held_object()
	item.body.reset_physics_interpolation()
	_update_equipment()
	carrying_changed.emit(carried)
	return true


func place(snap: SnapPoint) -> void:
	if not snap.can_place_carried(self):
		return
	snap.place(carried)
	_clear_carry()


func can_place(pose: Transform3D) -> bool:
	_carry_query.transform = pose * carried.shape.transform
	_carry_query.motion = Vector3.ZERO
	return get_world_3d().direct_space_state.intersect_shape(_carry_query, 1).is_empty()


func _release_carry() -> void:
	carried.release_at(carried.body.global_transform)
	_clear_carry()


func _clear_carry() -> void:
	carried = null
	_update_equipment()
	carrying_changed.emit(null)


func _update_held_object() -> void:
	# Sweep the real shape so looking towards a wall cannot drop the box through it.
	var pose: Transform3D = Transform3D(Basis(Vector3.UP, _yaw), _hold_point.global_position)
	var start: Vector3 = camera.global_position
	_carry_query.transform = Transform3D(pose.basis, start) * carried.shape.transform
	_carry_query.motion = pose.origin - start
	var fractions: PackedFloat32Array = get_world_3d().direct_space_state.cast_motion(_carry_query)
	if not fractions.is_empty():
		pose.origin = start.lerp(pose.origin, fractions[0])
	if can_place(pose):
		carried.body.global_transform = pose


func _update_stance(delta: float) -> void:
	var wants_crouch: bool = _crouch_toggled if Settings.preference("controls", "crouch_mode") == "toggle" else Input.is_action_pressed(&"crouch")
	var standing: float = float(_tuning["standing_eye_height"])
	if _crouched and not wants_crouch and not noclip:
		_stand_query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP * (standing + 0.12) * 0.5 + Vector3.UP * 0.02)
		wants_crouch = not get_world_3d().direct_space_state.intersect_shape(_stand_query, 1).is_empty()
	_crouched = wants_crouch
	var wanted: float = float(_tuning["crouching_eye_height"]) if _crouched else standing
	_eye_height = lerpf(_eye_height, wanted, 1.0 - exp(-float(_tuning["crouch_response"]) * delta))
	_set_capsule(_eye_height)


func _set_capsule(eye_height: float) -> void:
	var height: float = eye_height + 0.12
	(_collision.shape as CapsuleShape3D).height = height
	_collision.position.y = height * 0.5


func _update_footsteps(delta: float) -> void:
	if not is_on_floor():
		return
	var real_velocity: Vector3 = get_real_velocity()
	var distance: float = Vector2(real_velocity.x, real_velocity.z).length() * delta
	var stride: float = float(_tuning["footstep_distance"])
	_steps += distance
	if _steps < stride:
		return
	_steps = fmod(_steps, stride)
	_floor_ray.force_raycast_update()
	var floor_collider: Object = _floor_ray.get_collider()
	var surface: StringName = &"concrete"
	if floor_collider != null and floor_collider.has_meta(&"surface"):
		surface = StringName(floor_collider.get_meta(&"surface"))
	Audio.play_one_shot(SURFACE_SOUNDS.get(surface, SURFACE_SOUNDS[&"concrete"]))


func equip_lit_flashlight() -> void:
	if _auction_paddle:
		return
	_flashlight_on = true
	_select_tool(0)


func set_auction_paddle(equipped: bool) -> void:
	if _auction_paddle == equipped:
		return
	_auction_paddle = equipped
	_view_model.set_auction_paddle(equipped)
	_update_equipment()


func raise_bid_paddle(seconds: float) -> void:
	_view_model.raise_bid_paddle(seconds)


func _select_tool(slot: int) -> void:
	if _auction_paddle:
		return
	_tool_slot = slot
	_update_equipment()


func _toggle_flashlight() -> bool:
	if _auction_paddle or carried != null or _tool_slot != 0:
		return false
	_flashlight_on = not _flashlight_on
	_update_flashlight()
	return true


func _update_equipment() -> void:
	var tool: StringName = TOOL_IDS[_tool_slot]
	if carried != null or (_tool_slot != 0 and tool not in RunState.owned_tools):
		tool = &""
	_view_model.set_pose(_tool_slot, tool, carried)
	_update_flashlight()
	equipped_tool_changed.emit(&"" if _auction_paddle else tool)


func _update_flashlight() -> void:
	var lit: bool = not _auction_paddle and _flashlight_on and _tool_slot == 0 and carried == null
	if _lamp.visible != lit:
		_lamp.visible = lit
		flashlight_changed.emit(lit)


func _cancel_input() -> void:
	_mouse_look = Vector2.ZERO
	interactor.cancel_hold()


func _apply_settings(_section: String, key: String) -> void:
	camera.fov = float(Settings.preference("video", "fov"))
	_bob_enabled = bool(Settings.preference("video", "head_bob"))
	_shake_scale = float(Settings.preference("video", "camera_shake")) / 100.0
	_mouse_scale = Vector2(1.0, -1.0 if Settings.preference("controls", "invert_mouse") else 1.0)
	_mouse_scale *= float(_tuning["mouse_radians_per_pixel"]) * float(Settings.preference("controls", "mouse_sensitivity"))
	_stick_scale = Vector2(1.0, -1.0 if Settings.preference("controls", "invert_controller") else 1.0)
	_stick_scale *= float(_tuning["stick_radians_per_second"]) * float(Settings.preference("controls", "controller_sensitivity"))
	if key == "sprint_mode":
		_sprint_toggled = false
	if key == "crouch_mode":
		_crouch_toggled = _crouched
