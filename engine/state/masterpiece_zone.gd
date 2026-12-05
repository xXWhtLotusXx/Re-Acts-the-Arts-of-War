class_name MasterpieceZone
extends RefCounted

## The five shared Masterpiece slots. Each slot is empty or holds one player's
## Masterpiece card, identified by that card's position (0, 1, 2) in the mural.

const SLOT_COUNT: int = 5
const EMPTY: int = -1

## Owner of the card in each slot, or EMPTY.
var slot_owner: Array[int]
## Mural position of the card in each slot, or EMPTY.
var slot_card_position: Array[int]


## True when the player's three cards sit in three adjacent slots in mural
## order 0, 1, 2 from left to right (rulebook: "connected in the correct order").
func is_complete_for(player: int) -> bool:
	# Plain-English implementation:
	# 1. For each starting slot 0..SLOT_COUNT-3, check that slots s, s+1, s+2
	#    are owned by `player` and hold positions 0, 1, 2 respectively.
	# 2. Return true on the first match, otherwise false.
	assert(false, "not implemented: step 1.5")
	return false


func empty_slots() -> Array[int]:
	# Plain-English implementation:
	# 1. Return the indexes whose owner is EMPTY, in ascending order.
	assert(false, "not implemented: step 1.5")
	return []


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return {"slot_card_position": [...], "slot_owner": [...]}.
	assert(false, "not implemented: step 1.1")
	return {}


static func from_dict(data: Dictionary) -> MasterpieceZone:
	# Plain-English implementation:
	# 1. Copy both arrays; assert each has SLOT_COUNT entries.
	assert(false, "not implemented: step 1.1")
	return null
