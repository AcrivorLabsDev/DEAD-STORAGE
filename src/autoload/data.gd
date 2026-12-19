extends Node
## Loads and validates the data tables before exposing a read-only snapshot.

const ROOT: String = "res://data"
const SCHEMAS: String = ROOT + "/schemas"

var _tables: Dictionary[String, Dictionary] = {}
var validation_errors: PackedStringArray


func _ready() -> void:
	reload()


func table(id: String) -> Dictionary:
	## Return a copy so callers cannot change the loaded data.
	return _tables.get(id, {}).duplicate(true)


func reload() -> bool:
	## Publish a complete replacement only after every file passes validation.
	var next_tables: Dictionary[String, Dictionary] = {}
	validation_errors = PackedStringArray()
	for filename: String in DirAccess.get_files_at(ROOT):
		if filename.get_extension() != "json":
			continue
		var id: String = filename.get_basename()
		var file_path: String = ROOT.path_join(filename)
		var schema_path: String = SCHEMAS.path_join(id + ".schema.json")
		var document: JSON = _read_json(file_path)
		var schema: JSON = _read_json(schema_path)
		if document == null or schema == null:
			continue
		if not schema.data is Dictionary:
			validation_errors.append("%s $: expected a schema object" % schema_path)
			continue
		var error: String = DataSchema.validate(document.data, schema.data)
		if not error.is_empty():
			validation_errors.append("%s %s" % [file_path, error])
			continue
		if document.data is Dictionary:
			next_tables[id] = document.data
		else:
			validation_errors.append("%s $: expected a data table object" % file_path)
	# Check both directions so a missing starter table fails at startup and in exports.
	for filename: String in DirAccess.get_files_at(SCHEMAS):
		if filename.ends_with(".schema.json"):
			var data_path: String = ROOT.path_join(filename.trim_suffix(".schema.json") + ".json")
			if not FileAccess.file_exists(data_path):
				validation_errors.append("%s $: data file missing" % data_path)
	if next_tables.is_empty() and validation_errors.is_empty():
		validation_errors.append("%s $: no data tables found" % ROOT)
	if validation_errors.is_empty():
		var table_errors: Array[String] = [
			UnitGenerator.validate_tables(next_tables),
			AuctionModel.validate_rules(next_tables["auction"]),
			RivalBrain.validate_profiles(next_tables),
			ZoneMap.validate_table(next_tables["backroom_zones"])
		]
		for error: String in table_errors:
			if not error.is_empty():
				validation_errors.append(error)
	if not validation_errors.is_empty():
		for error: String in validation_errors:
			push_error(error)
		return false
	_tables = next_tables
	return true


func _read_json(path: String) -> JSON:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		validation_errors.append("%s $: %s" % [path, error_string(FileAccess.get_open_error())])
		return null
	var document: JSON = JSON.new()
	if document.parse(file.get_as_text()) != OK:
		validation_errors.append("%s line %d: %s" % [
			path, document.get_error_line(), document.get_error_message()
		])
		return null
	return document
