class_name KeyOrder
extends RefCounted

## The one place that decides key order in saved state, so equal states always
## produce identical bytes on every machine (var_to_bytes keeps insertion order).
## Keys are compared by their spelling: Array.sort() orders StringName values by
## where they happen to sit in memory, which differs between processes.
## Pure functions over plain data, like Direction's lookups.


## The dictionary's keys, ordered by their text (integers numerically, before text).
static func sorted_keys(dictionary: Dictionary) -> Array:
	# Plain-English implementation:
	# 1. Take the dictionary's keys.
	# 2. Sort them with _comes_before and return them.
	var keys: Array = dictionary.keys()
	keys.sort_custom(_comes_before)
	return keys


## A copy of `value` with every dictionary inside it, at every depth, rebuilt with
## its keys in sorted_keys order. Arrays keep their order (it is meaningful).
static func sorted_copy(value: Variant) -> Variant:
	# Plain-English implementation:
	# 1. For a dictionary, build a new one inserting its keys in sorted_keys order, each
	#    with a sorted copy of its value, and return it.
	# 2. For an array, duplicate it, replace each element with its sorted copy in
	#    place (order kept), and return it.
	# 3. Return any other value unchanged.
	if value is Dictionary:
		var sorted_dictionary: Dictionary = {}
		for key: Variant in sorted_keys(value):
			sorted_dictionary[key] = sorted_copy(value[key])
		return sorted_dictionary
	if value is Array:
		var copied_array: Array = (value as Array).duplicate()
		for index: int in range(copied_array.size()):
			copied_array[index] = sorted_copy(copied_array[index])
		return copied_array
	return value


static func _comes_before(first_key: Variant, second_key: Variant) -> bool:
	# Plain-English implementation:
	# 1. If both keys are integers, compare them numerically.
	# 2. If only one is an integer, it comes first.
	# 3. If both are Vector2i, compare in reading order: row, then column.
	# 4. Otherwise compare their spellings as text.
	var first_is_number: bool = first_key is int
	var second_is_number: bool = second_key is int
	if first_is_number and second_is_number:
		return first_key < second_key
	if first_is_number != second_is_number:
		return first_is_number
	if first_key is Vector2i and second_key is Vector2i:
		# Reading order: row, then column.
		return first_key.y < second_key.y or (first_key.y == second_key.y and first_key.x < second_key.x)
	return String(first_key) < String(second_key)
