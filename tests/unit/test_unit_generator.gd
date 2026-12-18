extends TestCase
## Exercises unit generation across individual requests and entire seeded runs.


func test_generation_is_independent_of_request_order() -> void:
	var generator: UnitGenerator = _generator()
	var expected: Array = _signature(generator.generate("GRAVEL-7Q4M", 2, 3, 1))
	generator.generate("LOCK-7Q4M", 1, 1, 0)
	generator.generate("GRAVEL-7Q4M", 4, 5, 0)
	assert_eq(_signature(generator.generate(" gravel-7q4m ", 2, 3, 1)), expected)
	assert_eq(_signature(_generator().generate("GRAVEL-7Q4M", 2, 3, 1)), expected)
	assert_ne(_signature(generator.generate("LOCK-7Q4M", 2, 3, 1)), expected)
	assert_eq(generator.units_per_day(1), 3)
	assert_eq(generator.units_per_day(5), 2)
	assert_eq(generator.generate("GRAVEL-7Q4M", 1, 5, 2), null)


func test_preview_overrides_leave_the_seeded_schedule_intact() -> void:
	var generator: UnitGenerator = _generator()
	var original: UnitData = generator.generate("GRAVEL-7Q4M", 1, 1, 0)
	var override: Dictionary = {"revision": 1, "archetype": "contractor", "force_cursed": true}
	var preview: UnitData = generator.generate("GRAVEL-7Q4M", 1, 1, 0, override)
	assert_eq(preview.archetype, &"contractor")
	assert_true(preview.has_cursed)
	assert_eq(_signature(preview), _signature(generator.generate("GRAVEL-7Q4M", 1, 1, 0, override)))
	assert_eq(_signature(generator.generate("GRAVEL-7Q4M", 1, 1, 0)), _signature(original))


func test_visible_items_are_unique_and_selected_from_seeded_contents() -> void:
	var unit: UnitData = _generator().generate("GRAVEL-7Q4M", 1, 1, 0)
	var stream: RandomNumberGenerator = RunRandom.stream("GRAVEL-7Q4M", 1, 1, "dressing")
	var shown: Array[StringName] = UnitDressing.choose_show_items(unit, stream, 3)
	assert_true(shown.size() >= 1 and shown.size() <= 3)
	var available: Array[StringName] = []
	for box: BoxData in unit.boxes:
		available.append_array(box.normal_item_ids)
	for item: StringName in shown:
		assert_has(available, item)
		available.erase(item)
		assert_eq(shown.count(item), 1)
	assert_eq(shown, UnitDressing.choose_show_items(unit, RunRandom.stream("GRAVEL-7Q4M", 1, 1, "dressing"), 3))


func test_first_run_monday_always_contains_the_little_dancer() -> void:
	var generator: UnitGenerator = _generator(true)
	for sample: int in 30:
		var found: Array[StringName] = []
		for index: int in generator.units_per_day(1):
			var unit: UnitData = generator.generate("FIRST-%d" % sample, 1, 1, index)
			for box: BoxData in unit.boxes:
				if box.cursed_item_id != &"":
					found.append(box.cursed_item_id)
		assert_eq(found, [&"little_dancer"])


func test_demo_rate_value_distribution_and_box_limits() -> void:
	var generator: UnitGenerator = _generator()
	var cursed_items: Dictionary = Data.table("cursed_items")["items"]
	var normal_items: Dictionary = Data.table("items_normal")["items"]
	var tiers: Dictionary = Data.table("loot_tables")["tiers"]
	var counts: Dictionary = {"S": [2, 3, 1, 3], "M": [3, 4, 1, 3], "L": [4, 6, 2, 3]}
	var values: Dictionary = {"S": [], "M": [], "L": []}
	var units: int = 0
	var cursed_units: int = 0
	var signed_cursed: int = 0
	var signed_clean: int = 0
	var doubles: int = 0
	for sample: int in 720:
		var seed_code: String = "SIM-%d" % sample
		var seen: Dictionary = {}
		for day: int in range(1, 6):
			var cursed_today: int = 0
			for index: int in generator.units_per_day(day):
				var unit: UnitData = generator.generate(seed_code, 1, day, index)
				var limits: Array = counts[unit.size]
				_between(unit.boxes.size(), limits[0], limits[1], "boxes in %s" % unit.size)
				var appraisal: float = 0.0
				var normal_value: int = 0
				var curse_count: int = 0
				for box: BoxData in unit.boxes:
					var item_count: int = box.normal_item_ids.size()
					if box.cursed_item_id != &"":
						item_count += 1
						curse_count += 1
						assert_false(seen.has(box.cursed_item_id))
						seen[box.cursed_item_id] = true
						var definition: Dictionary = cursed_items[box.cursed_item_id]
						var price_range: Array = definition["collector_range"]
						_between(box.collector_base_price, price_range[0], price_range[1], "Collector base")
						appraisal += box.collector_base_price * 0.5
						if day == 1:
							assert_has(definition["tags"], "active")
					_between(item_count, limits[2], limits[3], "items in %s" % unit.size)
					for item_index: int in box.normal_item_ids.size():
						var definition: Dictionary = normal_items[box.normal_item_ids[item_index]]
						var price_range: Array = tiers[definition["tier"]]["liquidation_range"]
						_between(box.liquidation_values[item_index], price_range[0], price_range[1], "liquidation value")
						normal_value += box.liquidation_values[item_index]
				_between(curse_count, 0, 2 if unit.size == &"L" else 1, "curses in %s" % unit.size)
				doubles += int(curse_count == 2)
				assert_eq(unit.has_cursed, curse_count > 0)
				assert_eq(unit.true_value, normal_value + appraisal)
				if unit.has_cursed:
					cursed_today += 1
					cursed_units += 1
					signed_cursed += int(not unit.signs.is_empty())
				else:
					signed_clean += int(not unit.signs.is_empty())
				values[unit.size].append(normal_value)
				units += 1
			if day == 1:
				assert_eq(cursed_today, 1)
	print("Cursed units: %d/%d (%.2f%%)" % [cursed_units, units, 100.0 * cursed_units / units])
	assert_eq(units, 10080)
	assert_almost_eq(float(cursed_units) / units, 0.35, 0.03)
	assert_almost_eq(float(signed_cursed) / cursed_units, 0.75, 0.03)
	assert_almost_eq(float(signed_clean) / (units - cursed_units), 0.05, 0.015)
	assert_true(doubles > 0)
	_check_distribution(values["S"], 300, 60, 700)
	_check_distribution(values["M"], 425, 120, 900)
	_check_distribution(values["L"], 750, 300, 1350)


func test_cursed_pool_never_repeats_or_refills_in_one_run() -> void:
	var generator: UnitGenerator = _generator()
	var seen: Dictionary = {}
	for week: int in range(1, 7):
		for day: int in range(1, 6):
			for index: int in generator.units_per_day(day):
				var unit: UnitData = generator.generate("LONG-7Q4M", week, day, index)
				for box: BoxData in unit.boxes:
					if box.cursed_item_id != &"":
						assert_false(seen.has(box.cursed_item_id))
						seen[box.cursed_item_id] = true
	assert_eq(seen.size(), Data.table("cursed_items")["items"].size())


func _between(value: int, low: int, high: int, label: String) -> void:
	if value < low or value > high:
		failures.append("%s expected %d to %d, got %d" % [label, low, high, value])


func _check_distribution(values: Array, mean: int, low: int, high: int) -> void:
	values.sort()
	var total: int = 0
	for value: int in values:
		total += value
	var sample_mean: float = float(total) / values.size()
	var p10: int = values[floori(0.10 * (values.size() - 1))]
	var p90: int = values[floori(0.90 * (values.size() - 1))]
	print("Normal loot (%d units) mean %.1f, p10 %d, p90 %d" % [values.size(), sample_mean, p10, p90])
	assert_almost_eq(sample_mean, float(mean), mean * 0.10)
	assert_almost_eq(float(p10), float(low), low * 0.15)
	assert_almost_eq(float(p90), float(high), high * 0.15)


func _generator(first_run: bool = false) -> UnitGenerator:
	var tables: Dictionary = {}
	for id: String in UnitGenerator.TABLE_IDS:
		tables[id] = Data.table(id)
	return UnitGenerator.new(tables, first_run)


func _signature(unit: UnitData) -> Array:
	var boxes: Array = []
	for box: BoxData in unit.boxes:
		boxes.append([box.normal_item_ids, box.liquidation_values, box.cursed_item_id, box.collector_base_price])
	return [unit.size, unit.archetype, unit.previous_tenant_name_key, unit.days_delinquent,
		boxes, unit.signs, unit.true_value]
