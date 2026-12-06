class_name ResourceCardCatalog
extends CardCatalog

## The game's card catalog: each Artist's artist.tres and card .tres files under
## data/artists/<artist>/. Everything is loaded when the catalog is created, in
## the composition root; a match never loads card data part way through.

const ARTISTS_FOLDER: String = "res://data/artists/"
const ARTIST_FILE_NAME: String = "artist.tres"

var _cards: Dictionary[StringName, CardDefinition] = {}
var _artists: Dictionary[StringName, ArtistDefinition] = {}


func _init(artist_folder_names: Array[StringName]) -> void:
	# Plain-English implementation:
	# 1. For each folder name, load ARTISTS_FOLDER/<name>/ARTIST_FILE_NAME as an
	#    ArtistDefinition; assert it loaded and that its id equals the folder
	#    name.
	# 2. Load every other .tres file in that folder that is a CardDefinition,
	#    keyed by its id; assert no id is used twice, across all Artists.
	# 3. Keep both dictionaries; card() and artist() only read them.
	assert(false, "not implemented: step 2.1")


func card(card_id: StringName) -> CardDefinition:
	assert(_cards.has(card_id), "There is no card %s in the catalog." % card_id)
	return _cards[card_id]


func artist(artist_id: StringName) -> ArtistDefinition:
	assert(_artists.has(artist_id), "There is no Artist %s in the catalog." % artist_id)
	return _artists[artist_id]


## Every card id loaded, for the validator and the transcript tests.
func card_ids() -> Array[StringName]:
	# Plain-English implementation:
	# 1. Return the loaded card ids, sorted by their text so the order is fixed.
	assert(false, "not implemented: step 2.1")
	return []
