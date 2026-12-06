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
	# 1. Return true when completed_slots_for(player) finds three slots, that is
	#    the player's cards sit in adjacent slots in mural order 0, 1, 2.
	return completed_slots_for(player).size() == 3


## The three slots holding the player's completed mural, left to right, or an
## empty list when it isn't complete.
func completed_slots_for(player: int) -> Array[int]:
	# Plain-English implementation:
	# 1. For each starting slot from 0 to SLOT_COUNT - 3, check that the three slots
	#    from it are owned by `player` and hold card positions 0, 1 and 2 in order.
	# 2. Return the first three slots that match.
	# 3. Return an empty list if none do.
	for first_slot: int in range(SLOT_COUNT - 2):
		var is_in_order: bool = true
		for offset: int in range(3):
			var slot: int = first_slot + offset
			if slot_owner[slot] != player or slot_card_position[slot] != offset:
				is_in_order = false
		if is_in_order:
			return [first_slot, first_slot + 1, first_slot + 2]
	return []


func empty_slots() -> Array[int]:
	# Plain-English implementation:
	# 1. Return the indexes whose owner is EMPTY, in ascending order.
	var empty: Array[int] = []
	for slot: int in range(SLOT_COUNT):
		if slot_owner[slot] == EMPTY:
			empty.append(slot)
	return empty


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return {"slot_card_position": [...], "slot_owner": [...]}.
	return {
		"slot_card_position": slot_card_position.duplicate(),
		"slot_owner": slot_owner.duplicate(),
	}


static func from_dict(data: Dictionary) -> MasterpieceZone:
	# Plain-English implementation:
	# 1. Copy both arrays; assert each has SLOT_COUNT entries.
	var zone: MasterpieceZone = MasterpieceZone.new()
	zone.slot_card_position.assign(data["slot_card_position"])
	zone.slot_owner.assign(data["slot_owner"])
	assert(zone.slot_owner.size() == SLOT_COUNT and zone.slot_card_position.size() == SLOT_COUNT,
			"A saved Masterpiece zone must have %d slots." % SLOT_COUNT)
	return zone
