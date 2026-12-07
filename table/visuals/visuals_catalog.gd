@abstract
class_name VisualsCatalog
extends RefCounted

## Every implemented Artist's ArtistVisuals, loaded once in the composition
## root, as the card catalog is.

@abstract func artist_visuals(artist_id: StringName) -> ArtistVisuals

@abstract func has_artist_visuals(artist_id: StringName) -> bool

## Problems found while loading (a missing file, an id that doesn't match its
## folder), for tests and the log.
@abstract func load_problems() -> Array[String]
