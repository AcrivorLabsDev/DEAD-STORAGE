extends TestCase
## Verifies that a box sums only its liquidation items.


func test_liquidation_ignores_the_cursed_item() -> void:
	var box: BoxData = BoxData.new()
	box.add_normal(&"fan", 22)
	box.add_normal(&"cone", 9)
	box.cursed_item_id = &"little_dancer"
	box.collector_base_price = 850
	assert_eq(box.normal_value(), 31)
