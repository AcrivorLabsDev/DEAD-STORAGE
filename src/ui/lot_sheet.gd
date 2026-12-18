class_name LotSheet
extends PanelContainer
## Displays a native-resolution clipboard while the auction keeps running.

const TYPEWRITER: Font = preload("res://assets/fonts/special_elite/SpecialElite-Regular.ttf")
const INK: Color = Color("#302721")

var _number: Label
var _details: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var border: StyleBoxFlat = StyleBoxFlat.new()
	border.bg_color = Color("#c5b998")
	border.border_color = Color("#544b40")
	border.set_border_width_all(13)
	border.shadow_color = Color(0, 0, 0, 0.55)
	border.shadow_size = 10
	border.shadow_offset = Vector2(0, 9)
	border.content_margin_left = 54
	border.content_margin_right = 54
	border.content_margin_top = 22
	border.content_margin_bottom = 54
	add_theme_stylebox_override(&"panel", border)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_theme_constant_override(&"separation", 19)
	add_child(rows)

	var clip: Panel = Panel.new()
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.custom_minimum_size = Vector2(132, 18)
	clip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var metal: StyleBoxFlat = StyleBoxFlat.new()
	metal.bg_color = Color("#6b6860")
	metal.border_color = Color("#938e81")
	metal.set_border_width_all(2)
	metal.set_corner_radius_all(5)
	clip.add_theme_stylebox_override(&"panel", metal)
	rows.add_child(clip)

	var facility_name: Label = _label(29)
	facility_name.text = tr("LOT_SHEET_FACILITY")
	rows.add_child(facility_name)
	_number = _label(62)
	rows.add_child(_number)
	var rule: ColorRect = ColorRect.new()
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.custom_minimum_size.y = 2
	rule.color = Color("#817357")
	rows.add_child(rule)
	_details = _label(30)
	_details.custom_minimum_size.x = 475
	_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details.add_theme_constant_override(&"line_spacing", 12)
	rows.add_child(_details)
	var flavour: Label = _label(27)
	flavour.text = tr("LOT_SHEET_FLAVOUR")
	flavour.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(flavour)

	set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	offset_left = -291.5
	offset_right = 291.5
	offset_top = -146.0
	offset_bottom = -146.0
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	hide()


func set_unit(number: int, unit: UnitData) -> void:
	_number.text = tr("LOT_SHEET_UNIT") % number
	_details.text = "\n".join([
		tr("LOT_SHEET_SIZE") % unit.size,
		tr("LOT_SHEET_DELINQUENT") % unit.days_delinquent,
		tr("LOT_SHEET_TENANT") % tr(unit.previous_tenant_name_key),
	])


func _label(font_size: int) -> Label:
	var label: Label = Label.new()
	label.add_theme_font_override(&"font", TYPEWRITER)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", INK)
	return label
