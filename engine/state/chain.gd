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
	return slots.is_empty()


## The slot number the next played Reaction would take.
func next_slot_number() -> int:
	# Plain-English implementation:
	# 1. Return the lowest slot number from 1..capacity that no slot occupies.
	for slot_number: int in range(1, capacity + 1):
		if slot_at(slot_number) == null:
			return slot_number
	assert(false, "The chain is full; there is no next slot.")
	return 0


func is_full() -> bool:
	# Plain-English implementation:
	# 1. True when the number of filled slots is at least capacity.
	return slots.size() >= capacity


## The slot with this number, or null.
func slot_at(slot_number: int) -> ChainSlot:
	# Plain-English implementation:
	# 1. Return the first slot whose index equals `slot_number`.
	# 2. Return null if no slot has it.
	for slot: ChainSlot in slots:
		if slot.index == slot_number:
			return slot
	return null


## The filled slot with the highest number, which resolves next; null when empty.
func top_slot() -> ChainSlot:
	# Plain-English implementation:
	# 1. Go through every slot, keeping the one with the highest index.
	# 2. Return it, or null when the chain is empty.
	var top: ChainSlot = null
	for slot: ChainSlot in slots:
		if top == null or slot.index > top.index:
			top = slot
	return top


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return capacity, consecutive_passes, is_resolving, and slots (each as
	#    to_dict(), sorted by slot index), keys sorted.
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
	# Plain-English implementation:
	# 1. Copy every field, rebuilding each slot with ChainSlot.from_dict.
	var chain: Chain = Chain.new()
	chain.capacity = data["capacity"]
	chain.consecutive_passes = data["consecutive_passes"]
	chain.is_resolving = data["is_resolving"]
	for saved_slot: Dictionary in data["slots"]:
		chain.slots.append(ChainSlot.from_dict(saved_slot))
	return chain
