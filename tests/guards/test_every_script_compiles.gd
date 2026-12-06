extends GutTest

## Guard: every project script compiles, even one no test loads yet. (Step 3.0
## once committed a stub with a parse error that went unnoticed until a test
## first loaded it.)

const SKIPPED_FOLDERS: Array[String] = ["res://addons/", "res://.godot/", "res://android/", "res://build/"]

var _scanner: SourceScanner = SourceScanner.new()


# Requirement: every .gd file outside the add-ons loads as a working script.
func test_every_script_compiles() -> void:
	# Given every script in the project outside the add-ons
	var paths: Array[String] = _scanner.scripts_under("res://", SKIPPED_FOLDERS)
	assert_gt(paths.size(), 100, "The scan should find the project's scripts.")
	# When each is loaded
	var broken: Array[String] = []
	for path: String in paths:
		var script: GDScript = load(path) as GDScript
		# Then it compiled: it can make instances, or it is abstract on purpose
		if script == null or not (script.can_instantiate() or script.is_abstract()):
			broken.append(path)
	assert_eq(broken, [] as Array[String], "Every script should compile.")
