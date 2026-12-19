extends TestCase
## Checks the item snapshot through the same JSON type conversions as a saved run.


func test_revealed_item_snapshot_round_trips() -> void:
	var item: ItemData = ItemData.new()
	item.catalog_id = &"little_dancer"
	item.asset_path = "res://music_box.glb"
	item.collector_base_price = 823
	item.cursed = true
	var restored: ItemData = ItemData.from_dict(JSON.parse_string(JSON.stringify(item.to_dict())))
	assert_eq(restored.to_dict(), item.to_dict())
	assert_eq(restored.name_key(), &"ITEM_LITTLE_DANCER")
