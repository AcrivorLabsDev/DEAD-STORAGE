extends TestCase
## Checks valid data and file-key diagnostics for invalid values.

const SCHEMA: Dictionary = {
	"type": "object",
	"required": ["starting_cash", "unit"],
	"additionalProperties": false,
	"properties": {
		"starting_cash": {"type": "integer", "minimum": 0},
		"unit": {"type": "string", "enum": ["small", "medium", "large"]},
	},
}


func test_valid_table_passes() -> void:
	assert_eq(DataSchema.validate({"starting_cash": 400.0, "unit": "small"}, SCHEMA), "")


func test_missing_key_names_the_key() -> void:
	assert_eq(DataSchema.validate({"unit": "small"}, SCHEMA), "$.starting_cash: required key missing")


func test_invalid_type_names_the_key() -> void:
	var error: String = DataSchema.validate({"starting_cash": "400", "unit": "small"}, SCHEMA)
	assert_eq(error, "$.starting_cash: expected integer")


func test_out_of_range_names_the_key() -> void:
	var error: String = DataSchema.validate({"starting_cash": -1, "unit": "small"}, SCHEMA)
	assert_eq(error, "$.starting_cash: expected at least 0")


func test_enum_rejects_unknown_values() -> void:
	var error: String = DataSchema.validate({"starting_cash": 400, "unit": "tall"}, SCHEMA)
	assert_true(error.begins_with("$.unit: expected one of"))
