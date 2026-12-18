class_name UnitGenerator
extends RefCounted
## Rolls independent unit contents and a without-replacement curse schedule for the run.

const TABLE_IDS: Array[String] = [
	"auction", "unit_archetypes", "loot_tables", "items_normal", "cursed_items", "signs"
]

var _auction: Dictionary
var _config: Dictionary
var _loot: Dictionary
var _cursed: Dictionary
var _first_run: bool

var _scheduled_seed: String
var _scheduled_days: int = 0
var _curse_schedule: Dictionary[Vector3i, PackedStringArray] = {}
var _available_curses: PackedStringArray


func _init(tables: Dictionary, first_run: bool = false) -> void:
	_auction = tables["auction"]
	_config = tables["unit_archetypes"]
	_loot = tables["loot_tables"]
	_cursed = tables["cursed_items"]
	_first_run = first_run


static func validate_tables(tables: Dictionary) -> String:
	## Check the references the per-file schemas cannot resolve.
	var config: Dictionary = tables["unit_archetypes"]
	var loot: Dictionary = tables["loot_tables"]
	var normal: Dictionary = tables["items_normal"]["items"]
	var cursed: Dictionary = tables["cursed_items"]
	var signs: Array = tables["signs"]["ids"]
	var assigned: Dictionary = {}
	for tier_id: String in loot["tiers"]:
		var tier: Dictionary = loot["tiers"][tier_id]
		if not _ascending_range(tier["liquidation_range"]):
			return "loot_tables: inverted liquidation range for %s" % tier_id
		for item_id: String in tier["items"]:
			if not normal.has(item_id) or normal[item_id]["tier"] != tier_id or assigned.has(item_id):
				return "loot_tables: invalid or duplicate %s item %s" % [tier_id, item_id]
			assigned[item_id] = true
	if assigned.size() != normal.size():
		return "items_normal: each item must appear in its loot tier"
	for id: String in config["archetypes"]:
		var archetype: Dictionary = config["archetypes"][id]
		if not loot["tables"].has(archetype["loot_table"]):
			return "unit_archetypes: missing loot table for %s" % id
		var sign_weights: Dictionary = archetype["sign_weights"]
		if sign_weights.is_empty():
			return "unit_archetypes: %s must have at least one sign weight" % id
		for sign_id: String in sign_weights:
			if not signs.has(sign_id):
				return "unit_archetypes: %s refers to unknown sign %s" % [id, sign_id]
	if config["archetypes"].is_empty() or not _ascending_range(config["days_delinquent"]):
		return "unit_archetypes: expected archetypes and an ascending delinquency range"
	for size: String in config["sizes"]:
		var limits: Dictionary = config["sizes"][size]
		if not _ascending_range(limits["box_count"]) or not _ascending_range(limits["items_per_box"]):
			return "unit_archetypes: inverted box or item count for %s" % size
		if float(limits["second_curse_chance"]) > 0.0 and int(limits["box_count"][0]) < 2:
			return "unit_archetypes: %s requires two boxes for two cursed items" % size
	var first_run_item: String = cursed["first_run_item"]
	if not cursed["items"].has(first_run_item) or "active" not in cursed["items"][first_run_item]["tags"]:
		return "cursed_items: first_run_item must reference an active item"
	for id: String in cursed["items"]:
		if not _ascending_range(cursed["items"][id]["collector_range"]):
			return "cursed_items: inverted Collector price range for %s" % id
	return ""


static func _ascending_range(span: Array) -> bool:
	return int(span[0]) <= int(span[1])


func units_per_day(day: int) -> int:
	if day < 1 or day > 5:
		return 0
	return _auction["units_per_day"]["friday" if day == 5 else "monday_to_thursday"]


func generate(run_seed: String, week: int, day: int, unit_index: int, preview: Dictionary = {}) -> UnitData:
	## Auction positions are zero based. The seed is normalized like the run autoload.
	if week < 1 or unit_index < 0 or unit_index >= units_per_day(day):
		return null
	var seed_code: String = run_seed.strip_edges().to_upper()
	_extend_curse_schedule(seed_code, (week - 1) * 5 + day)
	var revision: int = preview.get("revision", 0)
	var rng: RandomNumberGenerator = _unit_stream(seed_code, week, day, unit_index)
	if revision > 0:
		rng = RunRandom.stream(seed_code, week, day, "unit_preview_%d_%d" % [unit_index, revision])
	var unit: UnitData = UnitData.new(_config["cursed_appraisal_share"])
	unit.size = _size(rng)
	var archetypes: Dictionary = _config["archetypes"]
	unit.archetype = StringName(_weighted_id(rng, _weights(archetypes)))
	var override_archetype: String = preview.get("archetype", "")
	if archetypes.has(override_archetype):
		unit.archetype = StringName(override_archetype)
	var archetype: Dictionary = archetypes[unit.archetype]
	var tenants: Array = _config["tenant_name_keys"]
	unit.previous_tenant_name_key = StringName(tenants[rng.randi_range(0, tenants.size() - 1)])
	unit.days_delinquent = _range_roll(rng, _config["days_delinquent"])
	var curses: PackedStringArray = _curse_schedule.get(Vector3i(week, day, unit_index), PackedStringArray())
	if curses.size() > 1:
		unit.size = &"L"
	if curses.is_empty() and bool(preview.get("force_cursed", false)):
		var candidates: PackedStringArray = PackedStringArray(_cursed["items"].keys())
		candidates.sort()
		curses = PackedStringArray([candidates[rng.randi_range(0, candidates.size() - 1)]])
	_roll_boxes(unit, rng, _loot["tables"][archetype["loot_table"]], curses)
	var sign_chance: float = _config["cursed_sign_chance" if unit.has_cursed else "clean_sign_chance"]
	if rng.randf() < sign_chance:
		unit.signs.append(StringName(_weighted_id(rng, archetype["sign_weights"])))
	return unit


func _roll_boxes(
	unit: UnitData, rng: RandomNumberGenerator, tier_weights: Dictionary, curses: PackedStringArray
) -> void:
	var limits: Dictionary = _config["sizes"][unit.size]
	var tiers: Dictionary = _loot["tiers"]
	var box_count: int = _range_roll(rng, limits["box_count"])
	var curse_boxes: Array[int] = []
	for curse_id: String in curses:
		var index: int = rng.randi_range(0, box_count - 1 - curse_boxes.size())
		# Draw from the unoccupied boxes so each cursed item gets a separate box.
		for occupied: int in curse_boxes:
			if index >= occupied:
				index += 1
		curse_boxes.append(index)
		curse_boxes.sort()
	for index: int in box_count:
		var box: BoxData = BoxData.new()
		var item_count: int = _range_roll(rng, limits["items_per_box"])
		var curse_index: int = curse_boxes.find(index)
		if curse_index >= 0:
			box.cursed_item_id = StringName(curses[curse_index])
			box.collector_base_price = _range_roll(rng, _cursed["items"][box.cursed_item_id]["collector_range"])
			item_count -= 1
		for item_index: int in item_count:
			var tier: Dictionary = tiers[_weighted_id(rng, tier_weights)]
			var ids: Array = tier["items"]
			var item_id: StringName = StringName(ids[rng.randi_range(0, ids.size() - 1)])
			box.add_normal(item_id, _range_roll(rng, tier["liquidation_range"]))
		unit.boxes.append(box)


func _extend_curse_schedule(seed_code: String, through_day: int) -> void:
	if seed_code != _scheduled_seed or _scheduled_days == 0:
		_scheduled_seed = seed_code
		_scheduled_days = 0
		_curse_schedule.clear()
		_available_curses = PackedStringArray(_cursed["items"].keys())
		_available_curses.sort()
	# Replay only the curse assignment in chronological order so previews can be requested in any order.
	while _scheduled_days < through_day and not _available_curses.is_empty():
		@warning_ignore("integer_division")
		var week: int = _scheduled_days / 5 + 1
		var day: int = _scheduled_days % 5 + 1
		_schedule_day(week, day)
		_scheduled_days += 1


func _schedule_day(week: int, day: int) -> void:
	var day_rng: RandomNumberGenerator = RunRandom.stream(_scheduled_seed, week, day, "unit_curses")
	var count: int = units_per_day(day)
	if week == 1 and day == 1:
		var index: int = day_rng.randi_range(0, count - 1)
		var teaching_item: String = _cursed["first_run_item"]
		if not _first_run:
			var active: PackedStringArray = []
			for item_id: String in _available_curses:
				var tags: Array = _cursed["items"][item_id]["tags"]
				if tags.has("active"):
					active.append(item_id)
			teaching_item = active[day_rng.randi_range(0, active.size() - 1)]
		_available_curses.remove_at(_available_curses.find(teaching_item))
		_curse_schedule[Vector3i(week, day, index)] = PackedStringArray([teaching_item])
		return
	for index: int in count:
		if _available_curses.is_empty() or day_rng.randf() >= float(_config["cursed_chance"]):
			continue
		var assigned: PackedStringArray = [_take_curse(day_rng)]
		var size: StringName = _size(_unit_stream(_scheduled_seed, week, day, index))
		var second_chance: float = _config["sizes"][size]["second_curse_chance"]
		if not _available_curses.is_empty() and day_rng.randf() < second_chance:
			assigned.append(_take_curse(day_rng))
		_curse_schedule[Vector3i(week, day, index)] = assigned


func _take_curse(rng: RandomNumberGenerator) -> String:
	var index: int = rng.randi_range(0, _available_curses.size() - 1)
	var item_id: String = _available_curses[index]
	_available_curses.remove_at(index)
	return item_id


func _size(rng: RandomNumberGenerator) -> StringName:
	var sizes: Array = _config["sizes"].keys()
	return StringName(sizes[rng.randi_range(0, sizes.size() - 1)])


static func _unit_stream(seed_code: String, week: int, day: int, index: int) -> RandomNumberGenerator:
	return RunRandom.stream(seed_code, week, day, "unit_%d" % index)


static func _range_roll(rng: RandomNumberGenerator, span: Array) -> int:
	return rng.randi_range(int(span[0]), int(span[1]))


static func _weights(entries: Dictionary) -> Dictionary:
	var weights: Dictionary = {}
	for id: String in entries:
		weights[id] = entries[id]["weight"]
	return weights


static func _weighted_id(rng: RandomNumberGenerator, weights: Dictionary) -> String:
	var total: int = 0
	for weight: float in weights.values():
		total += int(weight)
	var roll: int = rng.randi_range(1, total)
	for id: String in weights:
		roll -= int(weights[id])
		if roll <= 0:
			return id
	return ""
