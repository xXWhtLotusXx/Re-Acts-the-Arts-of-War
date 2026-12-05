class_name Chain
extends RefCounted

## The React Chain: up to `capacity` slots (5 normally; the Fortune Teller's
## Ascended reaction can make a 6th in pull request 10). Slot numbers start at 1.

const STANDARD_CAPACITY: int = 5
const PASSES_TO_RESOLVE: int = 2

var capacity: int
## Filled slots in play order. Kept as a list, not a fixed array, so the Fortune
## Teller's face-down cards can occupy later slot numbers first.
var slots: Array[ChainSlot]
## Passes in a row since the last card was played. Playing any card resets it,
## so a player who passed may react again (ruling Q1).
var consecutive_passes: int
var is_resolving: bool


func is_empty() -> bool:
	# Plain-English implementation:
	# 1. True when `slots` has no entries.
	assert(false, "not implemented: step 1.3")
	return false


## The slot number the next played Reaction would take.
func next_slot_number() -> int:
	# Plain-English implementation:
	# 1. Return the lowest slot number from 1..capacity that no slot occupies.
	assert(false, "not implemented: step 1.3")
	return 0


func is_full() -> bool:
	# Plain-English implementation:
	# 1. True when the number of filled slots equals capacity.
	assert(false, "not implemented: step 1.3")
	return false


func to_dict() -> Dictionary:
	var slots_by_index: Array[ChainSlot] = slots.duplicate()
	slots_by_index.sort_custom(func(first: ChainSlot, second: ChainSlot) -> bool: return first.index < second.index)
	var saved_slots: Array[Dictionary] = []
	for slot: ChainSlot in slots_by_index:
		saved_slots.append(slot.to_dict())
	return {
		"capacity": capacity,
		"consecutive_passes": consecutive_passes,
		"is_resolving": is_resolving,
		"slots": saved_slots,
	}


static func from_dict(data: Dictionary) -> Chain:
	var chain: Chain = Chain.new()
	chain.capacity = data["capacity"]
	chain.consecutive_passes = data["consecutive_passes"]
	chain.is_resolving = data["is_resolving"]
	for saved_slot: Dictionary in data["slots"]:
		chain.slots.append(ChainSlot.from_dict(saved_slot))
	return chain
