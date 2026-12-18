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
