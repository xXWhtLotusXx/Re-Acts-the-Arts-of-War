extends GutTest

## Requirements for the engine's only source of randomness (step 1.1).


# Requirement: a given seed always produces the same values, on every machine,
# so a recorded match replays identically on the table and on phones.
func test_seed_42_matches_the_published_pcg32_reference_values() -> void:
	# Given a generator seeded with 42 (stream sequence 54, as in the PCG
	#   reference demo, https://www.pcg-random.org/)
	var generator: SeededRandomNumberGenerator = SeededRandomNumberGenerator.from_seed(42)
	# When six 32-bit values are drawn
	var drawn_values: Array[int] = []
	for draw_number: int in range(6):
		drawn_values.append(generator.next_unsigned_32())
	# Then they are the reference demo's published output, so any slip in
	#   masking, logical shifts or wrapping multiplication is caught
	# (The same test runs on the Android phone in step 5.5.)
	var published_reference_values: Array[int] = [
		0xa15c02b7, 0x7b47f409, 0xba1d3330, 0x83d2f293, 0xbfa4784b, 0xcbed606e,
	]
	assert_eq(drawn_values, published_reference_values,
			"Seed 42 should reproduce the PCG32 reference demo's published output.")


# Requirement: bounded draws are uniform, without modulo bias.
func test_draws_below_a_limit_stay_in_range_and_cover_it() -> void:
	# Given a generator seeded with 7
	var generator: SeededRandomNumberGenerator = SeededRandomNumberGenerator.from_seed(7)
	# When 600 values below 6 are drawn
	var times_each_value_was_drawn: Array[int] = [0, 0, 0, 0, 0, 0]
	var out_of_range_draws: int = 0
	for draw_number: int in range(600):
		var value: int = generator.next_integer_below(6)
		if value < 0 or value > 5:
			out_of_range_draws += 1
		else:
			times_each_value_was_drawn[value] += 1
	# Then every value is between 0 and 5, and each of the six values appears
	assert_eq(out_of_range_draws, 0, "Every draw below 6 should be between 0 and 5.")
	assert_false(times_each_value_was_drawn.has(0),
			"Each of the six values should appear in 600 draws; counts were %s." % [times_each_value_was_drawn])


# Requirement: shuffling returns a new order and never changes the input array.
func test_shuffled_returns_a_permutation_and_leaves_the_input_unchanged() -> void:
	# Given the array [1, 2, 3, 4, 5, 6, 7, 8] and a generator seeded with 99
	var original_values: Array = [1, 2, 3, 4, 5, 6, 7, 8]
	var generator: SeededRandomNumberGenerator = SeededRandomNumberGenerator.from_seed(99)
	# When it is shuffled
	var shuffled_values: Array = generator.shuffled(original_values)
	# Then the result holds exactly the same values
	var sorted_shuffled_values: Array = shuffled_values.duplicate()
	sorted_shuffled_values.sort()
	assert_eq(sorted_shuffled_values, [1, 2, 3, 4, 5, 6, 7, 8],
			"A shuffle should keep exactly the same values.")
	assert_ne(shuffled_values, [1, 2, 3, 4, 5, 6, 7, 8],
			"Seed 99 should actually reorder eight values.")
	# And the original array still reads [1, 2, 3, 4, 5, 6, 7, 8]
	assert_eq(original_values, [1, 2, 3, 4, 5, 6, 7, 8],
			"Shuffling should not change the array it was given.")


# Requirement: the generator's position survives saving and restoring.
func test_restored_generator_continues_with_identical_values() -> void:
	# Given a generator seeded with 42 that has drawn 5 values
	var original_generator: SeededRandomNumberGenerator = SeededRandomNumberGenerator.from_seed(42)
	for draw_number: int in range(5):
		original_generator.next_unsigned_32()
	# When it is restored from its own to_dict()
	var restored_generator: SeededRandomNumberGenerator = SeededRandomNumberGenerator.from_dict(original_generator.to_dict())
	# Then the restored and original generators draw the same next 10 values
	var original_draws: Array[int] = []
	var restored_draws: Array[int] = []
	for draw_number: int in range(10):
		original_draws.append(original_generator.next_unsigned_32())
		restored_draws.append(restored_generator.next_unsigned_32())
	assert_eq(restored_draws, original_draws,
			"A restored generator should continue with the same values as the original.")
