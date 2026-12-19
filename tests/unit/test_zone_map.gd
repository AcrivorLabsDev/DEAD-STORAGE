extends TestCase
## Covers capacity, atomic moves, and lighting with or without mains power.


func test_mains_and_local_lights_supply_zone_properties() -> void:
	var zones: ZoneMap = ZoneMap.new(Data.table("backroom_zones"))
	for power: bool in [false, true]:
		for overhead: bool in [false, true]:
			for lamp: bool in [false, true]:
				zones.power_on = power
				zones.set_light_on(&"overhead", overhead)
				zones.set_light_on(&"shelf_a_lamp", lamp)
				var a_lit: bool = power and (overhead or lamp)
				var b_lit: bool = power and overhead
				assert_eq(&"lit" in zones.properties(&"shelf_a_top"), a_lit)
				assert_eq(&"dark" in zones.properties(&"shelf_a_bottom"), not a_lit)
				assert_eq(&"lit" in zones.properties(&"shelf_b_bottom"), b_lit)
				assert_eq(&"dark" in zones.properties(&"shelf_b_bottom"), not b_lit)
				assert_true(&"dark" in zones.properties(&"locker"))
				assert_eq(zones.properties(&"freezer"), [&"cold", &"enclosed", &"dark"])
	zones.power_on = false
	assert_true(zones.set_light_source(&"candle", [&"shelf_a_top"], false, true))
	assert_true(zones.set_light_source(&"battery_lantern", [&"shelf_b_top"], false, true))
	assert_true(&"lit" in zones.properties(&"shelf_a_top"))
	assert_true(&"lit" in zones.properties(&"shelf_b_top"))
	assert_true(&"dark" in zones.properties(&"shelf_a_bottom"))
	assert_false(zones.set_light_source(&"candle", [&"missing"], false, true))
	assert_true(&"lit" in zones.properties(&"shelf_a_top"))
	zones.set_light_on(&"candle", false)
	assert_true(&"dark" in zones.properties(&"shelf_a_top"))


func test_full_or_unknown_target_preserves_previous_location() -> void:
	var zones: ZoneMap = ZoneMap.new(Data.table("backroom_zones"))
	assert_eq(zones.capacity_left(&"locker"), 2)
	assert_eq(zones.capacity_left(&"pallet"), 12)
	assert_eq(zones.capacity_left(&"overflow"), ZoneMap.UNLIMITED)
	assert_true(zones.move(&"doll", &"freezer"))
	assert_true(zones.move(&"mirror", &"shelf_b_top"))
	assert_false(zones.move(&"mirror", &"freezer"))
	assert_false(zones.move(&"mirror", &"missing"))
	assert_false(zones.move(&"", &"freezer"))
	assert_true(zones.move(&"doll", &"freezer"))
	assert_eq(zones.capacity_left(&"freezer"), 0)
	assert_eq(zones.zone_of(&"mirror"), &"shelf_b_top")
	assert_eq(zones.contents(&"freezer"), [&"doll"])
	assert_true(zones.move(&"doll", &"locker"))
	assert_true(zones.move(&"mirror", &"freezer"))
	assert_eq(zones.capacity_left(&"locker"), 1)
	assert_eq(zones.capacity_left(&"shelf_b_top"), 3)
	zones.remove(&"mirror")
	assert_eq(zones.zone_of(&"mirror"), &"")
	assert_eq(zones.capacity_left(&"freezer"), 1)
	assert_eq(zones.properties(&"missing"), [])


func test_table_rejects_unknown_coverage() -> void:
	var table: Dictionary = Data.table("backroom_zones")
	assert_eq(ZoneMap.validate_table(table), "")
	table["lights"]["overhead"]["coverage"].append("missing")
	assert_true(ZoneMap.validate_table(table).contains("missing"))
