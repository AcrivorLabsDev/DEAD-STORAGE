extends TestCase
## Verifies appraisal and the cursed flag derived from box contents.


func test_appraisal_includes_half_of_collector_base() -> void:
	var unit: UnitData = UnitData.new(0.5)
	var box: BoxData = BoxData.new()
	box.add_normal(&"fan", 22)
	unit.boxes.append(box)
	assert_false(unit.has_cursed)
	assert_eq(unit.true_value, 22.0)
	box.cursed_item_id = &"never_off"
	box.collector_base_price = 405
	assert_true(unit.has_cursed)
	assert_eq(unit.true_value, 224.5)
