class_name InlineCardCatalog
extends CardCatalog

## A card catalog that engine tests fill in themselves, inside the test body, so
## engine behaviour is proven without any card data files (decision D).

var _cards: Dictionary[StringName, CardDefinition] = {}
var _artists: Dictionary[StringName, ArtistDefinition] = {}


func add_card(definition: CardDefinition) -> void:
	_cards[definition.id] = definition


func add_artist(definition: ArtistDefinition) -> void:
	_artists[definition.id] = definition


func card(card_id: StringName) -> CardDefinition:
	assert(_cards.has(card_id), "The test never added card %s to its catalog." % card_id)
	return _cards[card_id]


func artist(artist_id: StringName) -> ArtistDefinition:
	assert(_artists.has(artist_id), "The test never added artist %s to its catalog." % artist_id)
	return _artists[artist_id]
