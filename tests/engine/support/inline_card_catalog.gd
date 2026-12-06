class_name InlineCardCatalog
extends CardCatalog

## A card catalog that engine tests fill in themselves, inside the test body, so
## engine behaviour is proven without any card data files (decision D).

var _cards: Dictionary[StringName, CardDefinition] = {}
var _artists: Dictionary[StringName, ArtistDefinition] = {}


func add_card(definition: CardDefinition) -> void:
	# Plain-English implementation:
	# 1. Store the definition under its id, replacing any card with the same id.
	_cards[definition.id] = definition


func add_artist(definition: ArtistDefinition) -> void:
	# Plain-English implementation:
	# 1. Store the definition under its id, replacing any Artist with the same id.
	_artists[definition.id] = definition


func card(card_id: StringName) -> CardDefinition:
	# Plain-English implementation:
	# 1. Assert the test added a card with this id.
	# 2. Return that card's definition.
	assert(_cards.has(card_id), "The test never added card %s to its catalog." % card_id)
	return _cards[card_id]


func artist(artist_id: StringName) -> ArtistDefinition:
	# Plain-English implementation:
	# 1. Assert the test added an Artist with this id.
	# 2. Return that Artist's definition.
	assert(_artists.has(artist_id), "The test never added artist %s to its catalog." % artist_id)
	return _artists[artist_id]


func has_card(card_id: StringName) -> bool:
	# Plain-English implementation:
	# 1. Return whether the test added a card with this id.
	return _cards.has(card_id)


func has_artist(artist_id: StringName) -> bool:
	# Plain-English implementation:
	# 1. Return whether the test added an Artist with this id.
	return _artists.has(artist_id)
