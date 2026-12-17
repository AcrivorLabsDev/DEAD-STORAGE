class_name PsxTestControls
extends PanelContainer
## Exposes the live shader globals and render counters in the developer test scene.

var world_viewport: SubViewport

var _sliders: Dictionary[StringName, HSlider]
var _values: Dictionary[StringName, Label]
var _sample_in: float
var _fog_picker: ColorPickerButton

@onready var _rows: VBoxContainer = %Sliders
@onready var _performance: Label = %Performance


func _ready() -> void:
	_add_slider(&"intensity", "DEBUG_PSX_INTENSITY", 0.0, 100.0, 1.0, set_intensity)
	for key: StringName in PsxLook.STRENGTHS:
		_add_slider(key, "DEBUG_PSX_" + String(key).to_upper(), 0.0, 1.0, 0.01, _set_effect_strength.bind(key))
	_add_slider(&"fog_start", "DEBUG_PSX_FOG_START", 0.0, 40.0, 0.25, _set_fog_start)
	_add_slider(&"fog_end", "DEBUG_PSX_FOG_END", 0.01, 60.01, 0.25, _set_fog_end)
	_add_slider(&"snap_width", "DEBUG_PSX_SNAP_WIDTH", 80.0, 4096.0, 1.0, _set_snap_width)
	_add_fog_color()
	refresh()


func _process(delta: float) -> void:
	if not visible or world_viewport == null:
		return
	_sample_in -= delta
	if _sample_in > 0.0:
		return
	_sample_in = 0.25
	var draws: int = world_viewport.get_render_info(
		Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME
	)
	_performance.text = "%s   %s" % [
		tr("DEBUG_FPS") % Engine.get_frames_per_second(),
		tr("DEBUG_DRAWS") % draws,
	]


func set_intensity(value: float) -> void:
	PsxLook.intensity = roundi(value)
	refresh()


func refresh() -> void:
	_show_value(&"intensity", PsxLook.intensity)
	for key: StringName in PsxLook.STRENGTHS:
		_show_value(key, PsxLook.get_strength(key))
	_show_value(&"fog_start", PsxLook.fog_start)
	_show_value(&"fog_end", PsxLook.fog_end)
	_show_snap_grid()
	_fog_picker.color = PsxLook.fog_color


func _add_slider(
	key: StringName, label_key: String, minimum: float, maximum: float, step_size: float, update: Callable
) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	var label: Label = Label.new()
	label.text = tr(label_key)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var slider: HSlider = HSlider.new()
	slider.custom_minimum_size.x = 70.0
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step_size
	slider.tooltip_text = label.text
	var value: Label = Label.new()
	value.custom_minimum_size.x = 58.0
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rows.add_child(row)
	row.add_child(label)
	row.add_child(slider)
	row.add_child(value)
	_sliders[key] = slider
	_values[key] = value
	slider.value_changed.connect(_on_slider_changed.bind(update))


func _add_fog_color() -> void:
	var row: HBoxContainer = HBoxContainer.new()
	var label: Label = Label.new()
	label.text = tr("DEBUG_PSX_FOG_COLOR")
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fog_picker = ColorPickerButton.new()
	_fog_picker.edit_alpha = false
	_fog_picker.custom_minimum_size.x = 70.0
	_fog_picker.color_changed.connect(_set_fog_color)
	_rows.add_child(row)
	row.add_child(label)
	row.add_child(_fog_picker)


func _on_slider_changed(value: float, update: Callable) -> void:
	update.call(value)
	refresh()


func _show_value(key: StringName, value: float) -> void:
	_sliders[key].set_value_no_signal(value)
	_values[key].text = "%d%%" % value if key == &"intensity" else "%.2f" % value


func _show_snap_grid() -> void:
	var size: Vector2i = PsxLook.snap_resolution
	_sliders[&"snap_width"].set_value_no_signal(size.x)
	_values[&"snap_width"].text = "%d×%d" % [size.x, size.y]


func _set_snap_width(value: float) -> void:
	var size: Vector2i = world_viewport.size
	PsxLook.snap_resolution = Vector2i(roundi(value), roundi(value * float(size.y) / float(size.x)))


func _set_fog_color(value: Color) -> void:
	PsxLook.fog_color = value


func _set_fog_start(value: float) -> void:
	PsxLook.fog_start = value


func _set_fog_end(value: float) -> void:
	PsxLook.fog_end = value


func _set_effect_strength(value: float, key: StringName) -> void:
	PsxLook.set_strength(key, value)
