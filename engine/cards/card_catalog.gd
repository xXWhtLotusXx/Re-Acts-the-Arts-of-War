@abstract
class_name CardCatalog
extends RefCounted

## Where card and Artist definitions come from. The real game reads .tres files
## (ResourceCardCatalog, pull request 2); engine tests use a catalog built inside
## each test, so engine behaviour is proven without any card data.

## Asserts that the card is in the catalog; ask has_card first when it may not be.
@abstract func card(card_id: StringName) -> CardDefinition

## Asserts that the Artist is in the catalog; ask has_artist first when it may not be.
@abstract func artist(artist_id: StringName) -> ArtistDefinition

@abstract func has_card(card_id: StringName) -> bool

@abstract func has_artist(artist_id: StringName) -> bool
