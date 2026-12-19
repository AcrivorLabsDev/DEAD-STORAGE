class_name GameSubtitles
extends VBoxContainer
## Pools subtitle rows and keeps the speaker, background and source direction readable.

const MAX_LINES: int = 3
const FADE_SECONDS: float = 0.32
const FONT: Font = preload("res://assets/fonts/special_elite/SpecialElite-Regular.ttf")
const FONT_SIZES: Dictionary[String, int] = {"small": 20, "medium": 25, "large": 32}

class Line:
	## Holds the controls and timing for one reusable caption.
	var panel: PanelContainer
	var background: StyleBoxFlat
	var speaker: Label
	var text: Label
	var arrow: Label
	var source: Node3D
	var remaining: float = 0.0

var camera: Camera3D
var _rows: Array[Line] = []
var _enabled: bool
var _directions: bool


func _ready() -> void:
	for index: int in MAX_LINES:
		_rows.append(_make_line())
	Settings.changed.connect(_settings_changed)
	Events.subtitle_started.connect(_show_line)
	_settings_changed("", "")
	set_process(false)


func _show_line(text_key: StringName, speaker: StringName, seconds: float, source: Node3D) -> void:
	if not text_key.is_empty():
		show_caption(tr(text_key), speaker, seconds, source)


func show_caption(text: String, speaker: StringName, seconds: float, source: Node3D) -> void:
	if not _enabled:
		return
	var row: Line = _rows.pop_front()
	_rows.append(row)
	move_child(row.panel, get_child_count() - 1)
	row.speaker.text = tr(speaker) if not speaker.is_empty() else ""
	row.speaker.visible = not speaker.is_empty()
	row.text.text = text
	row.source = source
	row.remaining = seconds + FADE_SECONDS
	row.panel.modulate.a = 1.0
	row.panel.show()
	_update_direction(row)
	set_process(true)


func _process(delta: float) -> void:
	var active: bool = false
	for row: Line in _rows:
		if row.remaining <= 0.0:
			continue
		row.remaining = maxf(row.remaining - delta, 0.0)
		row.panel.modulate.a = minf(row.remaining / FADE_SECONDS, 1.0)
		row.panel.visible = row.remaining > 0.0
		if row.panel.visible:
			active = true
			_update_direction(row)
	set_process(active)


func _update_direction(row: Line) -> void:
	if not _directions or not is_instance_valid(camera) or not is_instance_valid(row.source):
		row.arrow.hide()
		return
	var position_3d: Vector3 = row.source.global_position
	row.arrow.visible = not camera.is_position_in_frustum(position_3d)
	if not row.arrow.visible:
		return
	var local: Vector3 = camera.to_local(position_3d)
	if absf(local.x) >= absf(local.y) or local.z > 0.0:
		row.arrow.text = "←" if local.x < 0.0 else "→"
	else:
		row.arrow.text = "↑" if local.y > 0.0 else "↓"


func _settings_changed(section: String, _key: String) -> void:
	if not section.is_empty() and section != "accessibility":
		return
	_enabled = bool(Settings.preference("accessibility", "subtitles"))
	_directions = bool(Settings.preference("accessibility", "subtitle_directions"))
	var opacity: float = float(Settings.preference("accessibility", "subtitle_opacity")) / 100.0
	var font_size: int = FONT_SIZES[Settings.preference("accessibility", "subtitle_size")]
	for row: Line in _rows:
		row.background.bg_color.a = opacity
		for label: Label in [row.arrow, row.speaker, row.text]:
			label.add_theme_font_size_override(&"font_size", font_size)
		if not _enabled:
			row.remaining = 0.0
			row.panel.hide()


func _make_line() -> Line:
	var row: Line = Line.new()
	row.panel = PanelContainer.new()
	row.panel.hide()
	row.panel.mouse_filter = MOUSE_FILTER_IGNORE
	row.panel.size_flags_horizontal = SIZE_SHRINK_CENTER
	row.background = StyleBoxFlat.new()
	row.background.bg_color = Color(0.018, 0.016, 0.014)
	row.background.content_margin_left = 12.0
	row.background.content_margin_right = 12.0
	row.background.content_margin_top = 6.0
	row.background.content_margin_bottom = 6.0
	row.panel.add_theme_stylebox_override(&"panel", row.background)
	add_child(row.panel)
	var labels: HBoxContainer = HBoxContainer.new()
	labels.mouse_filter = MOUSE_FILTER_IGNORE
	labels.add_theme_constant_override(&"separation", 10)
	row.panel.add_child(labels)
	row.arrow = _add_label(labels)
	row.speaker = _add_label(labels, FONT)
	row.speaker.add_theme_color_override(&"font_color", Color("#ffc587"))
	row.text = _add_label(labels, FONT)
	row.text.custom_maximum_size.x = 620.0
	row.text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return row


func _add_label(parent: HBoxContainer, font: Font = null) -> Label:
	var label: Label = Label.new()
	label.mouse_filter = MOUSE_FILTER_IGNORE
	if font != null:
		label.add_theme_font_override(&"font", font)
	label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	label.add_theme_constant_override(&"outline_size", 3)
	parent.add_child(label)
	return label
