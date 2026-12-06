class_name ResourceCardCatalog
extends CardCatalog

## The game's card catalog: each Artist's artist.tres and card .tres files under
## data/artists/<artist>/. Everything is loaded when the catalog is created, in
## the composition root; a match never loads card data part way through.

const ARTISTS_FOLDER: String = "res://data/artists/"
const ARTIST_FILE_NAME: String = "artist.tres"

var _cards: Dictionary[StringName, CardDefinition] = {}
var _artists: Dictionary[StringName, ArtistDefinition] = {}
var _load_problems: Array[String] = []


func _init(artist_folder_names: Array[StringName]) -> void:
	# Plain-English implementation:
	# 1. For each folder name, load ARTISTS_FOLDER/<name>/ARTIST_FILE_NAME as an
	#    ArtistDefinition, and report it when it is missing or its id doesn't
	#    equal the folder name.
	# 2. Load every other .tres file in that folder that is a CardDefinition,
	#    keyed by its id; report a file that isn't one, and a card id used
	#    twice, across all Artists (the first one is kept).
	# 3. Keep both dictionaries; card() and artist() only read them.
	# (The stub asserted; problems are reported instead, through
	# load_problems() and push_error, because an exported build drops assert.)
	for folder_name: StringName in artist_folder_names:
		# 1. The Artist.
		var folder: String = ARTISTS_FOLDER + String(folder_name) + "/"
		var artist_definition: ArtistDefinition = load(folder + ARTIST_FILE_NAME) as ArtistDefinition
		if artist_definition == null:
			_report("%s%s is missing or isn't an ArtistDefinition." % [folder, ARTIST_FILE_NAME])
			continue
		if artist_definition.id != folder_name:
			_report("%s%s has the id %s; it should match its folder." % [folder, ARTIST_FILE_NAME, artist_definition.id])
		_artists[artist_definition.id] = artist_definition
		# 2. Its cards.
		for file_name: String in _resource_files_in(folder):
			if file_name == ARTIST_FILE_NAME:
				continue
			var card_definition: CardDefinition = load(folder + file_name) as CardDefinition
			if card_definition == null:
				_report("%s%s is not a CardDefinition." % [folder, file_name])
				continue
			if _cards.has(card_definition.id):
				_report("Card id %s is used by two files; %s%s is ignored." % [card_definition.id, folder, file_name])
				continue
			_cards[card_definition.id] = card_definition


## Every problem found while loading; empty when everything loaded. Also pushed
## as errors, because an exported build drops assert().
func load_problems() -> Array[String]:
	# Plain-English implementation:
	# 1. Return a copy of the problems found while loading.
	return _load_problems.duplicate()


func card(card_id: StringName) -> CardDefinition:
	# Plain-English implementation:
	# 1. Assert the card is in the catalog.
	# 2. Return it.
	assert(_cards.has(card_id), "There is no card %s in the catalog." % card_id)
	return _cards[card_id]


func artist(artist_id: StringName) -> ArtistDefinition:
	# Plain-English implementation:
	# 1. Assert the Artist is in the catalog.
	# 2. Return it.
	assert(_artists.has(artist_id), "There is no Artist %s in the catalog." % artist_id)
	return _artists[artist_id]


func has_card(card_id: StringName) -> bool:
	# Plain-English implementation:
	# 1. Return whether a card with this id was loaded.
	return _cards.has(card_id)


func has_artist(artist_id: StringName) -> bool:
	# Plain-English implementation:
	# 1. Return whether an Artist with this id was loaded.
	return _artists.has(artist_id)


## Every card id loaded, for the validator and the transcript tests.
func card_ids() -> Array[StringName]:
	# Plain-English implementation:
	# 1. Return the loaded card ids, sorted by their text so the order is fixed.
	var ids: Array[StringName] = []
	for card_id: Variant in KeyOrder.sorted_keys(_cards):
		ids.append(card_id)
	return ids


func _report(problem: String) -> void:
	# Plain-English implementation:
	# 1. Keep the problem for load_problems().
	# 2. Push it as an error too.
	_load_problems.append(problem)
	push_error(problem)


## The .tres files in a folder, sorted. An exported build lists them as
## "<name>.tres.remap"; load() takes the original name either way.
func _resource_files_in(folder: String) -> Array[String]:
	# Plain-English implementation:
	# 1. For each file in the folder, drop a ".remap" suffix.
	# 2. Keep the names that end in ".tres".
	# 3. Sort them and return them.
	var files: Array[String] = []
	for file_name: String in DirAccess.get_files_at(folder):
		var original_name: String = file_name.trim_suffix(".remap")
		if original_name.ends_with(".tres"):
			files.append(original_name)
	files.sort()
	return files
