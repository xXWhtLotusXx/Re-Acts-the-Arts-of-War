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
	assert(false, "not implemented: step 1.1")
	return {}


static func from_dict(data: Dictionary) -> BehaviourReference:
	# Plain-English implementation:
	# 1. Copy every field; assert on a missing key.
	assert(false, "not implemented: step 1.1")
	return null
