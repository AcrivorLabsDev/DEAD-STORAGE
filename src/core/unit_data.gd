class_name UnitData
extends RefCounted
## Represents the lot-sheet fields, sealed boxes and hidden appraisal of a unit.

var unit_number: int
var size: StringName
var archetype: StringName
var previous_tenant_name_key: StringName
var days_delinquent: int
var boxes: Array[BoxData] = []
var signs: Array[StringName] = []

var has_cursed: bool:
	get:
		for box: BoxData in boxes:
			if box.cursed_item_id != &"":
				return true
		return false

var true_value: float:
	get:
		var total: float = 0.0
		for box: BoxData in boxes:
			total += box.normal_value() + box.collector_base_price * _cursed_appraisal_share
		return total

var _cursed_appraisal_share: float


func _init(cursed_appraisal_share: float) -> void:
	_cursed_appraisal_share = cursed_appraisal_share
