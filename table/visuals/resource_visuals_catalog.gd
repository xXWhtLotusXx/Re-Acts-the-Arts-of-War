class_name ResourceVisualsCatalog
extends VisualsCatalog

## Each Artist's data/artists/<artist>/visuals/visuals.tres. A subfolder,
## because the card catalog reads every .tres directly in the Artist's folder
## as a card.

const ARTISTS_FOLDER: String = "res://data/artists/"
const VISUALS_FILE: String = "visuals/visuals.tres"

var _visuals: Dictionary[StringName, ArtistVisuals] = {}
var _problems: Array[String] = []


func _init(artist_folder_names: Array[StringName]) -> void:
	# Plain-English implementation:
	# 1. For each folder name, load ARTISTS_FOLDER/<name>/VISUALS_FILE as
	#    ArtistVisuals.
	# 2. Report a missing file, or an artist_id that doesn't equal the folder
	#    name (push_error, and keep it for load_problems()).
	# 3. Keep the rest, keyed by Artist id.
	assert(false, "not implemented: step 4.2")


func artist_visuals(artist_id: StringName) -> ArtistVisuals:
	# Plain-English implementation:
	# 1. Return the kept visuals for the Artist, or null.
	assert(false, "not implemented: step 4.2")
	return null


func has_artist_visuals(artist_id: StringName) -> bool:
	# Plain-English implementation:
	# 1. Return whether visuals were kept for the Artist.
	assert(false, "not implemented: step 4.2")
	return false


func load_problems() -> Array[String]:
	# Plain-English implementation:
	# 1. Return a copy of the reported problems.
	assert(false, "not implemented: step 4.2")
	return []
