extends GutTest

## Guard for vetting rule V15: engine behaviour is proven without card data.
## Lives outside tests/engine/ because it has to name what it forbids there.

const ENGINE_TESTS_FOLDER: String = "res://tests/engine/"
const DATA_FOLDER: String = "res://data/"
const ALWAYS_FORBIDDEN: Array[String] = ["res://data", "data/", "uid://", "ResourceCardCatalog", "ResourceLoader"]
## Card-test helpers load card data themselves, so their class names are
## forbidden too.
const CARD_TESTS_FOLDER: String = "res://tests/cards/"

var _scanner: SourceScanner = SourceScanner.new()


# Requirement: no engine test reaches real card data.
func test_engine_tests_use_no_card_data() -> void:
	# Given every .gd file under res://tests/engine/
	var engine_test_paths: Array[String] = _scanner.scripts_under(ENGINE_TESTS_FOLDER, [] as Array[String])
	assert_gt(engine_test_paths.size(), 10, "The scan should find the engine tests.")
	# And the class_name of every script under res://data/, besides the always
	#   forbidden names; the list of class names isn't empty, so the guard can't
	#   pass by finding nothing to forbid
	var data_class_names: Array[String] = _class_names_under(DATA_FOLDER)
	data_class_names.append_array(_class_names_under(CARD_TESTS_FOLDER))
	assert_gt(data_class_names.size(), 20, "The scan should find the card scripts' class names.")
	var forbidden: Array[String] = ALWAYS_FORBIDDEN.duplicate()
	forbidden.append_array(data_class_names)

	# When each is scanned (comments left out; a path in quotes still counts)
	var findings: Array[String] = []
	for path: String in engine_test_paths:
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		for line_index: int in range(lines.size()):
			var with_strings: String = _scanner.code_and_strings(lines[line_index])
			for name: String in forbidden:
				var pattern: String = name if name.contains("/") else "\\b%s\\b" % name
				if RegEx.create_from_string(pattern).search(with_strings) != null:
					findings.append("%s:%d mentions %s" % [path, line_index + 1, name])

	# Then none mentions any of them, and each finding names the file and line
	assert_eq(findings, [] as Array[String], "Engine tests should build what they need inline, never from card data.")


func _class_names_under(folder: String) -> Array[String]:
	# Plain-English implementation:
	# 1. Read every script under the folder line by line.
	# 2. Collect the name of each line that starts with class_name.
	# 3. Return the names.
	var names: Array[String] = []
	var class_name_line: RegEx = RegEx.create_from_string("^class_name\\s+(\\w+)")
	for path: String in _scanner.scripts_under(folder, [] as Array[String]):
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			var found: RegExMatch = class_name_line.search(line)
			if found != null:
				names.append(found.get_string(1))
	return names
