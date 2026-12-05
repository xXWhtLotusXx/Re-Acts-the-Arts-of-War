class_name Unit
extends RefCounted

## An Artist or a Summon standing on the Field Board. Plain data.

enum Kind {
	ARTIST,
	SUMMON,
}

var unit_id: int
var owner_player: int
var definition_id: StringName
var kind: Kind
var zone: Vector2i
var is_exhausted: bool
## Tokens riding on this unit (for example Ink), by token name. Tokens in a zone
## are kept on the Board instead.
var tokens: Dictionary[StringName, int]


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return every field above under its own name, keys in sorted order.
	# 2. Copy `tokens` with its keys sorted, so equal units serialize identically.
	assert(false, "not implemented: step 1.1")
	return {}


static func from_dict(data: Dictionary) -> Unit:
	# Plain-English implementation:
	# 1. Create a Unit and copy every field from `data`; assert on a missing key.
	assert(false, "not implemented: step 1.1")
	return null
