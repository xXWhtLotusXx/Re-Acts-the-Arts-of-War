class_name EffectReference
extends RefCounted

## Names one effect box on one card: the card's id plus the index of the effect
## on that card (Ability cards often have an A and a B). For Ability cards tied to
## a unit, `unit_id` names which unit's card was used; otherwise it is -1.

const NO_UNIT: int = -1

var card_id: StringName
var effect_index: int
var unit_id: int


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return {"card_id", "effect_index", "unit_id"}, keys sorted.
	assert(false, "not implemented: step 1.1")
	return {}


static func from_dict(data: Dictionary) -> EffectReference:
	# Plain-English implementation:
	# 1. Copy the three fields; assert on a missing key.
	assert(false, "not implemented: step 1.1")
	return null
