class_name ItemData
extends RefCounted
## Holds one revealed item's catalog ID, model and rolled prices.

var catalog_id: StringName
var asset_path: String
var liquidation_value: int
var collector_base_price: int
var cursed: bool


func name_key() -> StringName:
	return StringName("ITEM_" + String(catalog_id).to_upper())


func to_dict() -> Dictionary:
	return {
		"catalog_id": String(catalog_id),
		"asset_path": asset_path,
		"liquidation_value": liquidation_value,
		"collector_base_price": collector_base_price,
		"cursed": cursed,
	}


static func from_dict(fields: Dictionary) -> ItemData:
	var item: ItemData = ItemData.new()
	item.catalog_id = StringName(fields["catalog_id"])
	item.asset_path = fields["asset_path"]
	item.liquidation_value = int(fields["liquidation_value"])
	item.collector_base_price = int(fields["collector_base_price"])
	item.cursed = fields["cursed"]
	return item
