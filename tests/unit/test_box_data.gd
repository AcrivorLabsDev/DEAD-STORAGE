extends TestCase
## Verifies that a box sums only its liquidation items.


func test_liquidation_ignores_the_cursed_item() -> void:
	var box: BoxData = BoxData.new()
	box.add_normal(&"fan", 22)
	box.add_normal(&"cone", 9)
	box.cursed_item_id = &"little_dancer"
	box.collector_base_price = 850
	assert_eq(box.normal_value(), 31)


func test_box_snapshot_preserves_duplicates_and_exact_prices() -> void:
	var box: BoxData = BoxData.new()
	box.add_normal(&"cone", 4)
	box.add_normal(&"cone", 12)
	box.cursed_item_id = &"little_dancer"
	box.collector_base_price = 853
	var restored: BoxData = BoxData.from_dict(JSON.parse_string(JSON.stringify(box.to_dict())))
	assert_eq(restored.to_dict(), box.to_dict())
	var revealed: Array[ItemData] = restored.reveal(Data.table("items_normal")["items"], Data.table("cursed_items")["items"])
	assert_eq(revealed.size(), 3)
	assert_eq(revealed[0].liquidation_value, 4)
	assert_eq(revealed[1].liquidation_value, 12)
	assert_eq(revealed[2].collector_base_price, 853)
	assert_eq(revealed[2].liquidation_value, 0)
	assert_true(revealed[2].cursed)
