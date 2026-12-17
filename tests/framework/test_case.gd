class_name TestCase
extends RefCounted
## Records assertion failures for one test at a time.

var failures: PackedStringArray


func assert_eq(actual: Variant, expected: Variant) -> void:
	if actual != expected:
		failures.append("Expected %s, got %s" % [str(expected), str(actual)])


func assert_ne(actual: Variant, unexpected: Variant) -> void:
	if actual == unexpected:
		failures.append("Expected a value different from %s" % str(unexpected))


func assert_true(value: bool) -> void:
	assert_eq(value, true)


func assert_false(value: bool) -> void:
	assert_eq(value, false)


func assert_almost_eq(actual: float, expected: float, tolerance: float = 0.00001) -> void:
	if not absf(actual - expected) <= tolerance:
		failures.append("Expected %s within %s of %s" % [actual, tolerance, expected])


func assert_has(container: Variant, value: Variant) -> void:
	if value not in container:
		failures.append("Expected %s to contain %s" % [str(container), str(value)])
