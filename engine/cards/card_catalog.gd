@abstract
class_name CardCatalog
extends RefCounted

## Where card and Artist definitions come from. The real game reads .tres files
## (ResourceCardCatalog, pull request 2); engine tests use a catalog built inside
## each test, so engine behaviour is proven without any card data.

@abstract func card(card_id: StringName) -> CardDefinition

@abstract func artist(artist_id: StringName) -> ArtistDefinition
