class_name BehaviourReference
extends RefCounted

## Names the behaviour a resolution runs, saying explicitly which kind it is, so
## no field is reused for another meaning:
## - a card's effect box (card_id + effect_index, and the unit whose Ability card
##   it is, if any);
## - an Artist's setup (artist_id);
## - one of an Artist's passive triggers (artist_id + passive_index).
## Fields that don't apply to the kind are left at their empty values and are
## never read.

enum Kind {
	CARD_EFFECT,
	ARTIST_SETUP,
	ARTIST_PASSIVE,
}

const NO_UNIT: int = -1

var kind: Kind
var card_id: StringName
var effect_index: int
var unit_id: int
var artist_id: StringName
var passive_index: int


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return every field, keys sorted (the kind decides which are meaningful).
	return {
		"artist_id": artist_id,
		"card_id": card_id,
		"effect_index": effect_index,
		"kind": kind,
		"passive_index": passive_index,
		"unit_id": unit_id,
	}


static func from_dict(data: Dictionary) -> BehaviourReference:
	# Plain-English implementation:
	# 1. Copy every field; a missing key stops with a script error.
	var reference: BehaviourReference = BehaviourReference.new()
	reference.artist_id = data["artist_id"]
	reference.card_id = data["card_id"]
	reference.effect_index = data["effect_index"]
	reference.kind = data["kind"]
	reference.passive_index = data["passive_index"]
	reference.unit_id = data["unit_id"]
	return reference
