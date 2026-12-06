class_name StandeePresentationFactory
extends CharacterPresentationFactory

## Makes a StandeePresentation from the unit's standee art in its Artist's
## visuals.

var _visuals: VisualsCatalog


func _init(visuals: VisualsCatalog) -> void:
	# Plain-English implementation:
	# 1. Keep the visuals catalog.
	assert(false, "not implemented: step 4.3")


func create(definition_id: StringName, owner_artist_id: StringName) -> CharacterPresentation:
	# Plain-English implementation:
	# 1. Find the owner Artist's visuals and the standee art for the
	#    definition id; report an error and use a blank standee when missing.
	# 2. Return a new StandeePresentation with that art and the Artist's colour.
	assert(false, "not implemented: step 4.3")
	return null
