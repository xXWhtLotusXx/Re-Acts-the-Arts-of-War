@abstract
class_name CharacterPresentationFactory
extends RefCounted

## Makes the presentation for a unit, so the presenter never names a concrete
## presentation (vetting rule V24).

## A new presentation for a unit with this definition (an Artist id, or a
## Summon's unit definition id), whose owner plays `owner_artist_id` (for the
## art and the owner's colour), not yet in the tree.
@abstract func create(definition_id: StringName, owner_artist_id: StringName) -> CharacterPresentation
