extends TestCase
## Verifies that loaders expose independent copies of validated tables.


func test_table_copies_are_deep() -> void:
	var economy: Dictionary = Data.table("economy")
	var weekly_rent: Array = economy["weekly_rent"]
	weekly_rent.clear()
	assert_eq(Data.table("economy")["weekly_rent"].size(), 4)
