extends TestCase
## Verifies fresh scoped generators match the established run stream sequence.


func test_preserves_existing_run_stream_seed() -> void:
	var expected: int = '["GRAVEL-7Q4M",1,2,"auction"]'.sha256_buffer().decode_s64(0)
	var first: RandomNumberGenerator = RunRandom.stream("GRAVEL-7Q4M", 1, 2, "auction")
	assert_eq(first.seed, expected)
	assert_eq(first.randi(), RunRandom.stream("GRAVEL-7Q4M", 1, 2, "auction").randi())
	assert_ne(first.seed, RunRandom.stream("GRAVEL-7Q4M", 1, 2, "night").seed)
