class_name PlayerInteractor
extends RayCast3D
## Selects the first reachable target and tracks a press or hold against that target.

signal prompt_changed(key: StringName, hold: bool)
signal hold_progressed(fraction: float)

var target: Interactable
var _actor: Node
var _hold_default: float
var _elapsed: float
var _holding: bool
var _hold_seconds: float
var _prompt: StringName
var _skipped: Array[RID] = []


func setup(actor: Node, reach: float, hold_default: float) -> void:
	_actor = actor
	_hold_default = hold_default
	target_position = Vector3(0.0, 0.0, -reach)
	add_exception(actor as CollisionObject3D)


func update_focus() -> void:
	force_raycast_update()
	while is_colliding():
		var collider: Object = get_collider()
		var component: Interactable = Interactable.on_collider(collider)
		if component != null and component.can_interact(_actor):
			set_focus(component)
			break
		if collider is not Area3D:
			set_focus(null)
			break
		# Non-solid sensors may be layered in front of the visible object.
		var rid: RID = get_collider_rid()
		_skipped.append(rid)
		add_exception_rid(rid)
		force_raycast_update()
	if not is_colliding():
		set_focus(null)
	for rid: RID in _skipped:
		remove_exception_rid(rid)
	_skipped.clear()


func set_focus(next: Interactable) -> void:
	var duration: float = 0.0
	var key: StringName = &""
	if next != null:
		duration = next.hold_seconds
		if Settings.preference("accessibility", "interaction_mode") == "hold":
			duration = maxf(duration, _hold_default)
		key = next.prompt_key
	if target == next and _hold_seconds == duration and _prompt == key:
		return
	if is_instance_valid(target) and target is SnapPoint and target != next:
		(target as SnapPoint).show_preview(null)
	if next is SnapPoint and target != next:
		(next as SnapPoint).show_preview((_actor as StoragePlayer).carried)
	cancel_hold()
	target = next
	_hold_seconds = duration
	_prompt = key
	prompt_changed.emit(key, duration > 0.0)


func advance(delta: float, pressed: bool, down: bool) -> void:
	if not is_instance_valid(target):
		cancel_hold()
		return
	if pressed:
		if _hold_seconds <= 0.0:
			target.activate(_actor)
			return
		_holding = true
	if not _holding:
		return
	if not down and not pressed:
		cancel_hold()
		return
	_elapsed += delta
	hold_progressed.emit(minf(_elapsed / _hold_seconds, 1.0))
	if _elapsed >= _hold_seconds:
		target.activate(_actor)
		cancel_hold()


func cancel_hold() -> void:
	if _holding:
		hold_progressed.emit(0.0)
	_holding = false
	_elapsed = 0.0
