extends GutTest

## Requirements for the one place that orders keys in saved state (step 1.1).


# Requirement: names are ordered by spelling, however they were created. (Godot's
# Array.sort() orders StringName values by memory address, which differs between
# processes, so a table and a phone could otherwise disagree on a fingerprint.)
func test_names_are_ordered_by_spelling_regardless_of_creation_order() -> void:
	# Given a dictionary whose StringName keys were created in scrambled order
	var scrambled: Dictionary = {}
	for name_text: String in ["zeta_token_x", "scale_token_x", "block_token_x", "alpha_token_x", "mural_token_x", "ink_token_x"]:
		scrambled[StringName(name_text)] = 1
	# When its keys are sorted
	var ordered_keys: Array = KeyOrder.sorted_keys(scrambled)
	# Then they are in alphabetical order
	assert_eq(ordered_keys,
			[&"alpha_token_x", &"block_token_x", &"ink_token_x", &"mural_token_x", &"scale_token_x", &"zeta_token_x"],
			"Keys should be ordered by their spelling, not by when they were created.")


# Requirement: integers sort numerically, and zones in reading order.
func test_integers_sort_numerically_and_zones_in_reading_order() -> void:
	# Given integer keys and zone keys inserted out of order
	var unit_keyed: Dictionary = {10: "x", 2: "y", 33: "z"}
	var zone_keyed: Dictionary = {Vector2i(1, 2): 1, Vector2i(4, 0): 1, Vector2i(0, 2): 1}
	# When their keys are sorted
	# Then integers are numeric and zones go row by row
	assert_eq(KeyOrder.sorted_keys(unit_keyed), [2, 10, 33], "Integer keys should sort numerically.")
	assert_eq(KeyOrder.sorted_keys(zone_keyed), [Vector2i(4, 0), Vector2i(0, 2), Vector2i(1, 2)],
			"Zone keys should sort in reading order.")


# Requirement: a sorted copy orders every nested dictionary and keeps array order.
func test_sorted_copy_orders_nested_dictionaries_and_keeps_array_order() -> void:
	# Given nested dictionaries with keys out of order, inside an array
	var nested: Dictionary = {&"beta": [{&"zed": 1, &"aye": 2}, 3], &"alpha": {&"why": 1, &"ex": 2}}
	# When a sorted copy is made
	var sorted_value: Dictionary = KeyOrder.sorted_copy(nested)
	# Then every dictionary's keys are in order, and the array's order is unchanged
	assert_eq(sorted_value.keys(), [&"alpha", &"beta"], "Top-level keys should be sorted.")
	assert_eq((sorted_value[&"alpha"] as Dictionary).keys(), [&"ex", &"why"], "Nested keys should be sorted.")
	assert_eq(((sorted_value[&"beta"] as Array)[0] as Dictionary).keys(), [&"aye", &"zed"],
			"Dictionaries inside arrays should be sorted.")
	assert_eq((sorted_value[&"beta"] as Array)[1], 3, "Array order should be kept.")
