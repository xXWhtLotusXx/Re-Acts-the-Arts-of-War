extends GutTest

## Guard for the plain-English steps rule: every function a person reads opens
## with numbered steps saying how it works, so the algorithm can be reviewed
## without reading the code, and the steps can't quietly go missing.

const STEPS_HEADING: String = "# Plain-English implementation"
const SKIPPED_FOLDERS: Array[String] = ["res://addons/", "res://.godot/", "res://android/", "res://build/"]
const FOLDERS_THAT_MUST_BE_SCANNED: Array[String] = ["res://engine/", "res://data/", "res://tests/", "res://tools/"]
const TRIPLE_QUOTE: String = "\"\"\""

var _scanner: SourceScanner = SourceScanner.new()


# Requirement: every function with a body, outside the add-ons, starts its body
# with a "# Plain-English implementation" block holding at least a step "1.". Test cases (test_* in a test_*
# file) tell their given/when/then story instead, and @abstract declarations
# have no body.
func test_every_function_opens_with_plain_english_steps() -> void:
	# Given every script in the project outside the add-ons and build folders
	var script_paths: Array[String] = _scanner.scripts_under("res://", SKIPPED_FOLDERS)
	# And the scan reached every folder that holds project code
	for folder: String in FOLDERS_THAT_MUST_BE_SCANNED:
		var found_in_folder: bool = script_paths.any(func(path: String) -> bool: return path.begins_with(folder))
		assert_true(found_in_folder, "The scan should find scripts under %s." % folder)

	# When each function's first body line is read (text inside triple-quoted
	#   strings is source for other tests, not a function of this file)
	var findings: Array[String] = []
	for path: String in script_paths:
		findings.append_array(_functions_without_steps(path))

	# Then every function has the steps, and each finding names the file, line
	#   and function
	assert_eq(findings, [] as Array[String], "Every function should open with a '%s:' block of numbered steps." % STEPS_HEADING)


func _functions_without_steps(path: String) -> Array[String]:
	# Plain-English implementation:
	# 1. Read the file's lines, skipping any inside a triple-quoted string.
	# 2. For each line that declares a named function (not a lambda, not
	#    @abstract, not a test case in a test file), find where its signature
	#    ends: the line whose code, outside quotes and comments, ends with ":".
	# 3. The first non-blank line after the signature must start with the
	#    steps heading, and the comment lines that follow it must include a
	#    step "1."; otherwise record "path:line function".
	# 4. Return what was recorded.
	var declaration: RegEx = RegEx.create_from_string("^\\s*(static\\s+)?func\\s+(\\w+)\\s*\\(")
	var is_test_file: bool = path.get_file().begins_with("test_")
	var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
	var findings: Array[String] = []
	var is_inside_triple_quotes: bool = false
	for line_index: int in range(lines.size()):
		var line: String = lines[line_index]
		if line.count(TRIPLE_QUOTE) % 2 == 1:
			is_inside_triple_quotes = not is_inside_triple_quotes
			continue
		if is_inside_triple_quotes:
			continue
		var found: RegExMatch = declaration.search(_scanner.code_only(line))
		if found == null:
			continue
		var function_name: String = found.get_string(2)
		if is_test_file and function_name.begins_with("test_"):
			continue
		var body_index: int = _first_body_line(lines, line_index)
		if not _has_steps_at(lines, body_index):
			findings.append("%s:%d %s" % [path, line_index + 1, function_name])
	return findings


func _first_body_line(lines: PackedStringArray, declaration_index: int) -> int:
	# Plain-English implementation:
	# 1. From the declaration, walk forward to the line whose code (quotes and
	#    comments dropped) ends with ":", which ends a signature that may span
	#    several lines.
	# 2. From the line after it, skip blank lines.
	# 3. Return the index of the first non-blank line (past the end if none).
	var index: int = declaration_index
	while index < lines.size() and not _scanner.code_only(lines[index]).strip_edges().ends_with(":"):
		index += 1
	index += 1
	while index < lines.size() and lines[index].strip_edges().is_empty():
		index += 1
	return index


func _has_steps_at(lines: PackedStringArray, body_index: int) -> bool:
	# Plain-English implementation:
	# 1. The line at body_index must start with the steps heading.
	# 2. Walk the comment lines from there (the heading may run over several
	#    lines) and return true at the first one that is step "1.".
	# 3. Return false when the comments end without one.
	if body_index >= lines.size() or not lines[body_index].strip_edges().begins_with(STEPS_HEADING):
		return false
	var first_step: RegEx = RegEx.create_from_string("^#\\s*1\\.\\s")
	var index: int = body_index + 1
	while index < lines.size() and lines[index].strip_edges().begins_with("#"):
		if first_step.search(lines[index].strip_edges()) != null:
			return true
		index += 1
	return false
