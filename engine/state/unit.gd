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
## are kept on the Board instead. A missing name means 0; zero counts are not saved.
var tokens: Dictionary[StringName, int]


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return every field above under its own name, keys in sorted order.
	# 2. Copy `tokens` with its keys sorted and zero counts dropped, so equal units
	#    serialize identically.
	var sorted_tokens: Dictionary = {}
	for token_name: StringName in KeyOrder.sorted_keys(tokens):
		if tokens[token_name] != 0:
			sorted_tokens[token_name] = tokens[token_name]
	return {
		"definition_id": definition_id,
		"is_exhausted": is_exhausted,
		"kind": kind,
		"owner_player": owner_player,
		"tokens": sorted_tokens,
		"unit_id": unit_id,
		"zone": zone,
	}


static func from_dict(data: Dictionary) -> Unit:
	# Plain-English implementation:
	# 1. Create a Unit and copy every field from `data`; a missing key stops with a script error.
	var unit: Unit = Unit.new()
	unit.definition_id = data["definition_id"]
	unit.is_exhausted = data["is_exhausted"]
	unit.kind = data["kind"]
	unit.owner_player = data["owner_player"]
	var saved_tokens: Dictionary = data["tokens"]
	for token_name: StringName in saved_tokens:
		unit.tokens[token_name] = saved_tokens[token_name]
	unit.unit_id = data["unit_id"]
	unit.zone = data["zone"]
	return unit
