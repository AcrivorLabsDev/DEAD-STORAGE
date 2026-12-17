extends Node
## Provides isolated deterministic random streams for the current run day.

# Exclude 0, 1, I and O so a code can be read out loud or typed from a stream.
const CODE_ALPHABET: String = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ"

var _streams: Dictionary[String, RandomNumberGenerator] = {}
var _week: int
var _day: int
var _seed: String


func start_run(seed_code: String) -> void:
	## Normalize display codes and restart their random streams.
	RunState.seed_code = seed_code.strip_edges().to_upper()
	_streams.clear()


func stream(stream_name: String) -> RandomNumberGenerator:
	## Repeated requests on a run day share one generator and continue its sequence.
	if _seed != RunState.seed_code or _week != RunState.week or _day != RunState.day:
		_streams.clear()
		_seed = RunState.seed_code
		_week = RunState.week
		_day = RunState.day
	if not _streams.has(stream_name):
		var generator: RandomNumberGenerator = RandomNumberGenerator.new()
		# SHA-256 avoids dependence on Godot's Variant hash for the seed material.
		var material: String = JSON.stringify([_seed, _week, _day, stream_name])
		generator.seed = material.sha256_buffer().decode_s64(0)
		_streams[stream_name] = generator
	return _streams[stream_name]


func make_seed_code() -> String:
	## Draw fresh entropy only when choosing the code for a new run.
	var words: Array = Data.table("seed_words").get("words", [])
	if words.is_empty():
		return ""
	var entropy: PackedByteArray = Crypto.new().generate_random_bytes(8)
	var prefix: String = words[entropy.decode_u32(0) % words.size()]
	var suffix: String = ""
	for index: int in range(4, 8):
		suffix += CODE_ALPHABET[entropy[index] & 31]
	return "%s-%s" % [prefix, suffix]
