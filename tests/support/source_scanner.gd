class_name SourceScanner
extends RefCounted

## Reading GDScript source for the guard tests: finding scripts and stripping
## the parts of a line that aren't code.


## Every .gd file under `folder`, sub-folders included, skipping any folder in
## `skipped_folders` (each written like "res://tests/"). Sorted.
func scripts_under(folder: String, skipped_folders: Array[String]) -> Array[String]:
	var found: Array[String] = []
	if skipped_folders.has(folder):
		return found
	var directory: DirAccess = DirAccess.open(folder)
	assert(directory != null, "%s should be readable by the scan." % folder)
	if directory == null:
		return found
	directory.include_hidden = true
	for file_name: String in directory.get_files():
		if file_name.ends_with(".gd"):
			found.append(folder.path_join(file_name))
	for subfolder: String in directory.get_directories():
		found.append_array(scripts_under(folder.path_join(subfolder) + "/", skipped_folders))
	found.sort()
	return found


## The line without its comment and without anything inside quotes, so prose and
## messages that mention a name don't count. Inside quotes a backslash escapes
## the next character, so an escaped quote can't end the string early.
func code_only(line: String) -> String:
	return _strip(line, true)


## The line without its comment, keeping quoted text (to find paths such as
## "res://data" written in strings).
func code_and_strings(line: String) -> String:
	return _strip(line, false)


func _strip(line: String, drops_strings: bool) -> String:
	var code: String = ""
	var quote: String = ""
	var is_raw: bool = false
	var is_escaped: bool = false
	var previous: String = ""
	for character: String in line:
		if quote.is_empty():
			if character == "#":
				break
			if character == "\"" or character == "'":
				quote = character
				# r"..." is a raw string: a backslash in it escapes nothing.
				is_raw = previous == "r"
				if not drops_strings:
					code += character
				continue
			code += character
			previous = character
			continue
		if not drops_strings:
			code += character
		if is_escaped:
			is_escaped = false
		elif character == "\\" and not is_raw:
			is_escaped = true
		elif character == quote:
			quote = ""
	return code
