extends GutTest

## Guard for the card-effect statelessness rule (CardEffect: loaded Resources are
## shared, so an effect must keep nothing between calls; vetting rule V21).

const ARTIST_FOLDERS: Array[StringName] = [&"calligrapher", &"dancer"]
const DATA_FOLDER: String = "res://data/artists/"
const SHARED_FOLDER: String = "res://data/shared/"
const ALLOWED_TRIGGER_VARIABLE: String = "behaviour"

var _scanner: SourceScanner = SourceScanner.new()


# Requirement: no card effect script declares a variable; constants only.
func test_card_effect_scripts_declare_no_variables() -> void:
	# Given every *_effect.gd file under res://data/artists/
	var effect_paths: Array[String] = _effect_script_paths()
	# And the scan found at least one effect script per Artist
	for artist_id: StringName in ARTIST_FOLDERS:
		var found_for_artist: bool = effect_paths.any(func(path: String) -> bool: return path.begins_with(DATA_FOLDER + String(artist_id) + "/"))
		assert_true(found_for_artist, "The scan should find %s's effect scripts." % artist_id)

	# When each is scanned (comments and text in quotes left out)
	var class_level_variable: RegEx = RegEx.create_from_string("^(@\\w+(\\([^)]*\\))?\\s+)*(static\\s+)?var\\s")
	var findings: Array[String] = []
	for path: String in effect_paths:
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		for line_index: int in range(lines.size()):
			if class_level_variable.search(_scanner.code_only(lines[line_index])) != null:
				findings.append("%s:%d declares a variable" % [path, line_index + 1])

	# Then none declares a var at class level, exported, static or neither (a
	#   static one would carry state across every match), and each finding names
	#   the file and line
	assert_eq(findings, [] as Array[String], "Card effects should hold no data of their own; use constants.")


# Requirement: no card effect class has a script variable anywhere in its class
# chain, inherited ones included.
func test_card_effect_classes_have_no_script_variables() -> void:
	# Given every behaviour on every card of the loaded catalog, every setup
	#   behaviour, and every passive trigger's behaviour
	var catalog: ResourceCardCatalog = ResourceCardCatalog.new(ARTIST_FOLDERS)
	var behaviours: Dictionary[String, CardEffect] = {}
	for artist_id: StringName in ARTIST_FOLDERS:
		var artist_definition: ArtistDefinition = catalog.artist(artist_id)
		_remember(behaviours, artist_definition.setup_behaviour)
		for passive: TriggerCondition in artist_definition.passive_triggers:
			_remember(behaviours, passive.triggered_behaviour())
	for card_id: StringName in catalog.card_ids():
		for box: EffectDefinition in catalog.card(card_id).effects:
			_remember(behaviours, box.behaviour)

	# When each one's property list is read
	var findings: Array[String] = []
	for script_path: String in behaviours:
		for property: Dictionary in behaviours[script_path].get_property_list():
			if (property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0:
				findings.append("%s has the variable %s" % [script_path, property["name"]])

	# Then no property is a script variable
	assert_eq(findings, [] as Array[String], "Card effects should hold no data of their own, inherited data included.")
	# And the behaviours checked are exactly the *_effect.gd files on disk
	var checked_paths: Array[String] = []
	checked_paths.assign(behaviours.keys())
	checked_paths.sort()
	assert_eq(checked_paths, _effect_script_paths(), "Every effect script should be used by some card, setup or passive, and checked here.")


# Requirement: a passive trigger is shared like a card effect, so its only
# variable is the behaviour it hands out, and no data script keeps a static
# variable.
func test_passive_triggers_hold_only_their_behaviour() -> void:
	# Given every passive trigger of the loaded Artists
	var catalog: ResourceCardCatalog = ResourceCardCatalog.new(ARTIST_FOLDERS)
	var triggers_checked: int = 0
	var findings: Array[String] = []
	for artist_id: StringName in ARTIST_FOLDERS:
		for passive: TriggerCondition in catalog.artist(artist_id).passive_triggers:
			triggers_checked += 1
			# When its script variables are listed
			for property: Dictionary in passive.get_property_list():
				if (property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and property["name"] != ALLOWED_TRIGGER_VARIABLE:
					findings.append("%s has the variable %s" % [passive.get_script().resource_path, property["name"]])
	# Then the only one is "behaviour"
	assert_gt(triggers_checked, 0, "The check should find the Dancer's passive triggers.")
	# And no script under data/ declares a static variable (property lists
	#   don't show static variables, so this is read from the source)
	var static_variable: RegEx = RegEx.create_from_string("^\\s*static\\s+var\\s")
	for path: String in _scanner.scripts_under(DATA_FOLDER, [] as Array[String]):
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		for line_index: int in range(lines.size()):
			if static_variable.search(_scanner.code_only(lines[line_index])) != null:
				findings.append("%s:%d declares a static variable" % [path, line_index + 1])
	assert_eq(findings, [] as Array[String], "A passive trigger should hold nothing but its behaviour, and no card script any static variable.")


func _remember(behaviours: Dictionary[String, CardEffect], behaviour: CardEffect) -> void:
	# Plain-English implementation:
	# 1. Skip a missing behaviour.
	# 2. Store the behaviour under its script's path.
	if behaviour != null:
		behaviours[behaviour.get_script().resource_path] = behaviour


# Requirement: the shared pieces card effects hold as constants (an Artist's
# *_moves.gd, and every .tres under data/shared/) are shared like the effects
# themselves, so they keep no state either.
func test_shared_card_pieces_have_no_script_variables() -> void:
	# Given every *_moves.tres beside an Artist's data and every .tres in
	#   res://data/shared/
	var piece_paths: Array[String] = []
	for folder: String in [DATA_FOLDER, SHARED_FOLDER]:
		for path: String in _resource_paths_under(folder):
			if folder == SHARED_FOLDER or path.ends_with("_moves.tres"):
				piece_paths.append(path)
	# And the scan found the Calligrapher's moves and the EXHAUST ME cost
	assert_true(piece_paths.has(DATA_FOLDER + "calligrapher/pieces/calligrapher_moves.tres"), "The scan should find the Calligrapher's moves.")
	assert_true(piece_paths.has(SHARED_FOLDER + "exhaust_me_cost.tres"), "The scan should find the EXHAUST ME cost.")

	# When each is loaded and its property list read
	var findings: Array[String] = []
	for path: String in piece_paths:
		for property: Dictionary in load(path).get_property_list():
			if (property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0:
				findings.append("%s has the variable %s" % [path, property["name"]])

	# Then none has a script variable, inherited or static ones included
	assert_eq(findings, [] as Array[String], "Shared card pieces should hold no data of their own; use constants.")


func _resource_paths_under(folder: String) -> Array[String]:
	# Plain-English implementation:
	# 1. Open the folder, asserting it can be read.
	# 2. Collect every .tres file in it and, scanned the same way, in its
	#    sub-folders; return the paths sorted.
	var found: Array[String] = []
	var directory: DirAccess = DirAccess.open(folder)
	assert(directory != null, "%s should be readable by the scan." % folder)
	if directory == null:
		return found
	for file_name: String in directory.get_files():
		if file_name.ends_with(".tres"):
			found.append(folder.path_join(file_name))
	for subfolder: String in directory.get_directories():
		found.append_array(_resource_paths_under(folder.path_join(subfolder) + "/"))
	found.sort()
	return found

func _effect_script_paths() -> Array[String]:
	# Plain-English implementation:
	# 1. Return every script under res://data/artists/ whose name ends in _effect.gd.
	return _scanner.scripts_under(DATA_FOLDER, [] as Array[String]).filter(
			func(path: String) -> bool: return path.ends_with("_effect.gd"))
