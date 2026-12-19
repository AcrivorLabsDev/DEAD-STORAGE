class_name ZoneMap
extends RefCounted
## Tracks workshop contents and derives illumination from active sources and their coverage.

const UNLIMITED: int = -1

var power_on: bool = true
var _zones: Dictionary
var _locations: Dictionary[StringName, StringName] = {}
var _contents: Dictionary[StringName, Array] = {}
var _light_coverage: Dictionary[StringName, Array] = {}
var _mains_lights: Dictionary[StringName, bool] = {}
var _lights_on: Dictionary[StringName, bool] = {}


func _init(table: Dictionary) -> void:
	_zones = table["zones"].duplicate(true)
	for zone_id: StringName in _zones:
		_contents[zone_id] = []
	for light_id: StringName in table["lights"]:
		var light: Dictionary = table["lights"][light_id]
		set_light_source(light_id, light["coverage"], light["mains"], light["starts_on"])


static func validate_table(table: Dictionary) -> String:
	for light_id: String in table["lights"]:
		for zone_id: String in table["lights"][light_id]["coverage"]:
			if not table["zones"].has(zone_id):
				return "backroom_zones: light %s covers unknown zone %s" % [light_id, zone_id]
	return ""


func zone_of(item_id: StringName) -> StringName:
	return _locations.get(item_id, &"")


func zone_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	ids.assign(_contents.keys())
	return ids


func contents(zone_id: StringName) -> Array[StringName]:
	var ids: Array[StringName] = []
	ids.assign(_contents.get(zone_id, []))
	return ids


func properties(zone_id: StringName) -> Array[StringName]:
	var result: Array[StringName] = []
	if not _zones.has(zone_id):
		return result
	result.assign(_zones[zone_id]["properties"])
	var lit: bool = false
	for light_id: StringName in _lights_on:
		if light_is_lit(light_id) and zone_id in _light_coverage[light_id]:
			lit = true
			break
	result.append(&"lit" if lit else &"dark")
	return result


func set_light_source(light_id: StringName, coverage: Array, mains: bool, enabled: bool) -> bool:
	if light_id.is_empty():
		return false
	var covered: Array[StringName] = []
	for zone_id: StringName in coverage:
		if not _zones.has(zone_id):
			return false
		covered.append(zone_id)
	_light_coverage[light_id] = covered
	_mains_lights[light_id] = mains
	_lights_on[light_id] = enabled
	return true


func set_light_on(light_id: StringName, enabled: bool) -> void:
	if _lights_on.has(light_id):
		_lights_on[light_id] = enabled


func light_is_switched_on(light_id: StringName) -> bool:
	return _lights_on.get(light_id, false)


func light_is_lit(light_id: StringName) -> bool:
	return light_is_switched_on(light_id) and (power_on or not _mains_lights[light_id])


func toggle_all_lights() -> void:
	var turn_on: bool = not _lights_on.values().has(true)
	for light_id: StringName in _lights_on:
		set_light_on(light_id, turn_on)


func capacity_left(zone_id: StringName) -> int:
	if not _zones.has(zone_id):
		return 0
	var capacity: int = int(_zones[zone_id]["capacity"])
	return UNLIMITED if capacity == UNLIMITED else capacity - _contents[zone_id].size()


func move(item_id: StringName, zone_id: StringName) -> bool:
	if item_id.is_empty() or not _zones.has(zone_id):
		return false
	if zone_of(item_id) == zone_id:
		return true
	if capacity_left(zone_id) == 0:
		return false
	remove(item_id)
	_contents[zone_id].append(item_id)
	_locations[item_id] = zone_id
	return true


func remove(item_id: StringName) -> void:
	if _locations.has(item_id):
		_contents[_locations[item_id]].erase(item_id)
		_locations.erase(item_id)
