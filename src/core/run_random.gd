class_name RunRandom
extends RefCounted
## Derives isolated random streams from a run seed and a stable scope.


static func stream(seed_code: String, week: int, day: int, stream_name: String) -> RandomNumberGenerator:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	# SHA-256 keeps seed derivation independent of the engine's Variant hash.
	var material: String = JSON.stringify([seed_code, week, day, stream_name])
	generator.seed = material.sha256_buffer().decode_s64(0)
	return generator
