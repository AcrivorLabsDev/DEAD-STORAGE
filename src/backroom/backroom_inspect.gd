class_name BackroomInspect
extends Control
## Shows a centered item model with independent look and zoom controls.

signal closed(take_item: bool)

@onready var _pivot: Node3D = %InspectPivot
@onready var _camera: Camera3D = %InspectCamera
@onready var _preview: SubViewport = %InspectViewport
@onready var _title: Label = %ItemName
@onready var _price: Label = %ItemPrice
@onready var _controls: Label = %InspectControls

var _model: BackroomItemModel
var _controller: int = -1


func _ready() -> void:
	var preview_texture: TextureRect = %Preview
	preview_texture.texture = _preview.get_texture()
	Settings.bindings_changed.connect(_refresh_controls)


func show_item(item: ItemData) -> void:
	_model = BackroomItemModel.new()
	_model.fit(item.asset_path, 0.95, 0.95, true)
	_pivot.add_child(_model)
	_pivot.rotation = Vector3(-0.14, -0.38, 0.0)
	_camera.position.z = 2.1
	_title.text = tr(item.name_key())
	_price.text = tr("BACKROOM_CURSED_PRICE") if item.cursed else tr("BACKROOM_PRICE") % item.liquidation_value
	_refresh_controls()
	_preview.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	show()


func clear_item() -> void:
	hide()
	_preview.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if is_instance_valid(_model):
		_pivot.remove_child(_model)
		_model.queue_free()


func set_input_device(device: int) -> void:
	_controller = device
	if visible:
		_refresh_controls()


func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		closed.emit(false)
	elif event.is_action_pressed(&"interact"):
		closed.emit(true)
	elif event is InputEventMouseMotion:
		_rotate(event.screen_relative * 0.008)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom(-0.18)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom(0.18)


func _process(delta: float) -> void:
	if not visible:
		return
	var stick: Vector2 = Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down")
	_rotate(stick * delta * 2.6)
	_zoom(Input.get_axis(&"move_forward", &"move_back") * delta)


func _rotate(amount: Vector2) -> void:
	_pivot.rotation.y = wrapf(_pivot.rotation.y + amount.x, -PI, PI)
	_pivot.rotation.x = clampf(_pivot.rotation.x + amount.y, -PI * 0.5, PI * 0.5)


func _zoom(amount: float) -> void:
	_camera.position.z = clampf(_camera.position.z + amount, 1.5, 3.2)


func _refresh_controls() -> void:
	var slot: int = int(_controller >= 0)
	var take_label: String = InputGlyphs.text_label(Settings.bindings.current["interact"][slot])
	var back_label: String = InputGlyphs.text_label(Settings.bindings.current["pause"][slot])
	var zoom_keys: Array = [
		InputGlyphs.text_label(Settings.bindings.current["move_forward"][slot]),
		InputGlyphs.text_label(Settings.bindings.current["move_back"][slot]),
	]
	var movement_help: String = tr("BACKROOM_INSPECT_CONTROLLER") if slot == 1 else tr("BACKROOM_INSPECT_MOUSE")
	_controls.text = movement_help + "\n" + tr("BACKROOM_INSPECT_ACTIONS") % [
		"/".join(zoom_keys), take_label, back_label,
	]
