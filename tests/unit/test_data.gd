extends TestCase
## Verifies that loaders expose independent copies of validated tables.


func test_table_copies_are_deep() -> void:
	var economy: Dictionary = Data.table("economy")
	var weekly_rent: Array = economy["weekly_rent"]
	weekly_rent.clear()
	assert_eq(Data.table("economy")["weekly_rent"].size(), 4)


func test_all_unit_item_assets_exist() -> void:
	var normal: Dictionary = Data.table("items_normal")["items"]
	assert_eq(normal.size(), 40)
	for table_id: String in ["items_normal", "cursed_items"]:
		var items: Dictionary = Data.table(table_id)["items"]
		for entry: Dictionary in items.values():
			assert_true(ResourceLoader.exists(entry["asset_path"]))


func test_unit_tables_reject_unknown_references() -> void:
	var tables: Dictionary = {}
	for id: String in UnitGenerator.TABLE_IDS:
		tables[id] = Data.table(id)
	assert_eq(UnitGenerator.validate_tables(tables), "")
	tables["unit_archetypes"]["archetypes"]["estate"]["loot_table"] = "absent"
	assert_true(UnitGenerator.validate_tables(tables).contains("missing loot table for estate"))
