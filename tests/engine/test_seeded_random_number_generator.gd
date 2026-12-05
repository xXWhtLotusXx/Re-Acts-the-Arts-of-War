extends GutTest

## Requirements for the engine's only source of randomness (step 1.1).


# Requirement: a given seed always produces the same values, on every machine,
# so a recorded match replays identically on the table and on phones.
func test_seed_12345_produces_the_known_first_ten_values() -> void:
	# Given a generator seeded with 12345
	# When ten 32-bit values are drawn
	# Then they equal the ten values hard-coded in this test (taken from the
	#   PCG32 reference implementation with the same seeding), so any change in
	#   the algorithm or in integer handling is caught
	fail_test("not implemented: step 1.1")


# Requirement: bounded draws are uniform, without modulo bias.
func test_draws_below_a_limit_stay_in_range_and_cover_it() -> void:
	# Given a generator seeded with 7
	# When 600 values below 6 are drawn
	# Then every value is between 0 and 5, and each of the six values appears
	fail_test("not implemented: step 1.1")


# Requirement: shuffling returns a new order and never changes the input array.
func test_shuffled_returns_a_permutation_and_leaves_the_input_unchanged() -> void:
	# Given the array [1, 2, 3, 4, 5, 6, 7, 8] and a generator seeded with 99
	# When it is shuffled
	# Then the result holds exactly the same values
	# And the original array still reads [1, 2, 3, 4, 5, 6, 7, 8]
	fail_test("not implemented: step 1.1")


# Requirement: the generator's position survives saving and restoring.
func test_restored_generator_continues_with_identical_values() -> void:
	# Given a generator seeded with 42 that has drawn 5 values
	# When it is restored from its own to_dict()
	# Then the restored and original generators draw the same next 10 values
	fail_test("not implemented: step 1.1")
