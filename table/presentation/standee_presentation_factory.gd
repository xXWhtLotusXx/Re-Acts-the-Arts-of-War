class_name StandeePresentationFactory
extends CharacterPresentationFactory

## Makes a StandeePresentation from the unit's standee art in its Artist's
## visuals.

var _visuals: VisualsCatalog


func _init(visuals: VisualsCatalog) -> void:
	# Plain-English implementation:
	# 1. Keep the visuals catalog.
	_visuals = visuals


func create(definition_id: StringName, owner_artist_id: StringName) -> CharacterPresentation:
	# Plain-English implementation:
	# 1. Find the owner Artist's visuals and the standee art for the
	#    definition id; report an error and use a blank standee when missing.
	# 2. Return a new StandeePresentation with that art and the Artist's colour.
	var visuals: ArtistVisuals = _visuals.artist_visuals(owner_artist_id)
	var colour: Color = Color.WHITE if visuals == null else visuals.colour
	var art: StandeeArt = null if visuals == null else visuals.standees.get(definition_id, null)
	if art == null:
		push_error("No standee art for %s of %s." % [definition_id, owner_artist_id])
		art = StandeeArt.new()
		var blank: Image = Image.create_empty(2, 3, false, Image.FORMAT_RGBA8)
		blank.fill(colour)
		art.front = ImageTexture.create_from_image(blank)
	return StandeePresentation.new(art, colour)
