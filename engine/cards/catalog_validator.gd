@abstract
class_name CatalogValidator
extends RefCounted

## Checks card data before a match can use it. Card data is typed by hand into
## .tres files, so mistakes a type checker can't see (a missing copy count, an
## effect with no behaviour, a deck that doesn't add up) are caught here, once,
## when the catalog is loaded, rather than as a strange game later.

## Every problem found in the given Artists and their cards, each as one
## readable sentence naming the Artist or card; empty when the data is sound.
@abstract func problems_in(catalog: CardCatalog, artist_ids: Array[StringName]) -> Array[String]
