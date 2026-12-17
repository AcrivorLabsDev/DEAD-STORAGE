extends TestCase
## Verifies reproducible sequences and the shareable seed code.

const EXAMPLE_SEED: String = "GRAVEL-7Q4M"


func test_same_seed_week_and_day_repeat() -> void:
	var expected: Array[int] = _sample(EXAMPLE_SEED, 1, 1)
	assert_eq(_sample(EXAMPLE_SEED, 1, 1), expected)


func test_seed_week_and_day_each_change_the_sequence() -> void:
	var expected: Array[int] = _sample(EXAMPLE_SEED, 1, 1)
	assert_ne(_sample("LOCK-7Q4M", 1, 1), expected)
	assert_ne(_sample(EXAMPLE_SEED, 2, 1), expected)
	assert_ne(_sample(EXAMPLE_SEED, 1, 2), expected)
	assert_eq(_sample(EXAMPLE_SEED, 1, 1), expected)


func test_streams_do_not_advance_each_other() -> void:
	var expected: Array[int] = _sample(EXAMPLE_SEED, 1, 1)
	Rng.start_run(EXAMPLE_SEED)
	var other: RandomNumberGenerator = Rng.stream("night")
	var auction: RandomNumberGenerator = Rng.stream("auction")
	assert_ne(other.seed, auction.seed)
	for value: int in expected:
		other.randi()
		assert_eq(Rng.stream("auction").randi(), value)


func test_day_changes_reset_cached_streams() -> void:
	RunState.week = 1
	RunState.day = 1
	Rng.start_run(EXAMPLE_SEED)
	var first_value: int = Rng.stream("auction").randi()
	RunState.day = 2
	assert_ne(Rng.stream("auction").randi(), first_value)
	RunState.day = 1
	assert_eq(Rng.stream("auction").randi(), first_value)


func test_seed_code_format_and_round_trip() -> void:
	var code: String = Rng.make_seed_code()
	var pattern: RegEx = RegEx.create_from_string("^[A-Z]+-[2-9A-HJ-NP-Z]{4}$")
	assert_true(pattern.search(code) != null)
	assert_has(Data.table("seed_words")["words"], code.get_slice("-", 0))
	var expected: Array[int] = _sample(code, 1, 1)
	assert_eq(_sample(" " + code.to_lower() + " ", 1, 1), expected)
	assert_eq(RunState.seed_code, code)


func _sample(seed_code: String, week: int, day: int) -> Array[int]:
	RunState.week = week
	RunState.day = day
	Rng.start_run(seed_code)
	var stream: RandomNumberGenerator = Rng.stream("auction")
	var samples: Array[int] = []
	for index: int in 4:
		samples.append(stream.randi())
	return samples
