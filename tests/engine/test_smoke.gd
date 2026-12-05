extends GutTest

# Requirement: the headless test runner discovers and runs tests.
func test_runner_executes_tests() -> void:
	# Given the test runner started headless
	# When it reaches this test
	# Then this assertion is counted as a pass
	assert_true(true, "The runner should reach and execute this test.")
