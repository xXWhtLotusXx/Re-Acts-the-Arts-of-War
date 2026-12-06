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
	for folder_name: StringName in artist_folder_names:
		var path: String = ARTISTS_FOLDER + String(folder_name) + "/" + VISUALS_FILE
		var visuals: ArtistVisuals = load(path) as ArtistVisuals if ResourceLoader.exists(path) else null
		if visuals == null:
			_report("%s is missing or isn't ArtistVisuals." % path)
			continue
		if visuals.artist_id != folder_name:
			_report("%s has the Artist id %s; it should match its folder." % [path, visuals.artist_id])
			continue
		_visuals[visuals.artist_id] = visuals


func artist_visuals(artist_id: StringName) -> ArtistVisuals:
	# Plain-English implementation:
	# 1. Return the kept visuals for the Artist, or null.
	return _visuals.get(artist_id, null)


func has_artist_visuals(artist_id: StringName) -> bool:
	# Plain-English implementation:
	# 1. Return whether visuals were kept for the Artist.
	return _visuals.has(artist_id)


func load_problems() -> Array[String]:
	# Plain-English implementation:
	# 1. Return a copy of the reported problems.
	return _problems.duplicate()


func _report(problem: String) -> void:
	# Plain-English implementation:
	# 1. Report the problem as an error and keep it.
	push_error(problem)
	_problems.append(problem)
