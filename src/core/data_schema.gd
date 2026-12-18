class_name DataSchema
extends RefCounted
## Validates JSON values against the schema keywords used by game data.

const TYPES: Array[String] = ["object", "array", "string", "boolean", "integer", "number"]


static func validate(value: Variant, schema: Dictionary, path: String = "$") -> String:
	var kind: String = str(schema.get("type", ""))
	if not TYPES.has(kind):
		return "%s: unknown schema type '%s'" % [path, kind]
	if not _matches_type(value, kind):
		return "%s: expected %s" % [path, kind]
	if schema.has("enum"):
		var choices: Array = schema["enum"]
		if not choices.has(value):
			return "%s: expected one of %s" % [path, str(choices)]
	match kind:
		"object":
			return _validate_object(value, schema, path)
		"string":
			if schema.get("format") == "resource_path" and not ResourceLoader.exists(value):
				return "%s: resource does not exist (%s)" % [path, value]
			if schema.has("pattern"):
				var pattern: String = schema["pattern"]
				var regex: RegEx = RegEx.new()
				if regex.compile(pattern) != OK:
					return "%s: invalid schema pattern" % path
				if regex.search(value) == null:
					return "%s: expected a string matching %s" % [path, pattern]
		"array":
			var entries: Array = value
			if entries.size() < int(schema.get("minItems", 0)):
				return "%s: expected at least %d entries" % [path, schema["minItems"]]
			if schema.has("maxItems") and entries.size() > int(schema["maxItems"]):
				return "%s: expected at most %d entries" % [path, schema["maxItems"]]
			for index: int in entries.size():
				var error: String = validate(entries[index], schema["items"], "%s[%d]" % [path, index])
				if not error.is_empty():
					return error
		"integer", "number":
			if schema.has("minimum") and value < schema["minimum"]:
				return "%s: expected at least %s" % [path, schema["minimum"]]
			if schema.has("maximum") and value > schema["maximum"]:
				return "%s: expected at most %s" % [path, schema["maximum"]]
	return ""


static func _validate_object(value: Dictionary, schema: Dictionary, path: String) -> String:
	var properties: Dictionary = schema.get("properties", {})
	for key: String in schema.get("required", []):
		if not value.has(key):
			return "%s.%s: required key missing" % [path, key]
	for key: String in value:
		var field_path: String = "%s.%s" % [path, key]
		if properties.has(key):
			var error: String = validate(value[key], properties[key], field_path)
			if not error.is_empty():
				return error
		else:
			var additional: Variant = schema.get("additionalProperties", true)
			if additional is Dictionary:
				var error: String = validate(value[key], additional, field_path)
				if not error.is_empty():
					return error
			elif not bool(additional):
				return "%s: unknown key" % field_path
	return ""


static func _matches_type(value: Variant, kind: String) -> bool:
	match kind:
		"object":
			return value is Dictionary
		"array":
			return value is Array
		"string":
			return value is String
		"boolean":
			return value is bool
		"integer":
			return value is int or (value is float and is_finite(value) and floor(value) == value)
		"number":
			return value is int or (value is float and is_finite(value))
	return false
