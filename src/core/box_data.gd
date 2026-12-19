class_name BoxData
extends RefCounted
## Stores rolled item IDs and parallel dollar values for one sealed unit box.

var normal_item_ids: Array[StringName] = []
var liquidation_values: Array[int] = []
var cursed_item_id: StringName = &""
var collector_base_price: int = 0


func add_normal(item_id: StringName, value: int) -> void:
	normal_item_ids.append(item_id)
	liquidation_values.append(value)


func normal_value() -> int:
	var total: int = 0
	for value: int in liquidation_values:
		total += value
	return total


func reveal(normal_catalog: Dictionary, cursed_catalog: Dictionary) -> Array[ItemData]:
	var revealed: Array[ItemData] = []
	for index: int in normal_item_ids.size():
		var item: ItemData = ItemData.new()
		item.catalog_id = normal_item_ids[index]
		item.asset_path = normal_catalog[item.catalog_id]["asset_path"]
		item.liquidation_value = liquidation_values[index]
		revealed.append(item)
	if not cursed_item_id.is_empty():
		var item: ItemData = ItemData.new()
		item.catalog_id = cursed_item_id
		item.asset_path = cursed_catalog[item.catalog_id]["asset_path"]
		item.collector_base_price = collector_base_price
		item.cursed = true
		revealed.append(item)
	return revealed


func to_dict() -> Dictionary:
	return {
		"normal_item_ids": normal_item_ids.duplicate(),
		"liquidation_values": liquidation_values.duplicate(),
		"cursed_item_id": String(cursed_item_id),
		"collector_base_price": collector_base_price,
	}


static func from_dict(fields: Dictionary) -> BoxData:
	var box: BoxData = BoxData.new()
	for index: int in fields["normal_item_ids"].size():
		box.add_normal(StringName(fields["normal_item_ids"][index]), int(fields["liquidation_values"][index]))
	box.cursed_item_id = StringName(fields["cursed_item_id"])
	box.collector_base_price = int(fields["collector_base_price"])
	return box
