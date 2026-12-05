class_name ResolutionRecord
extends RefCounted

## One resolution that may stop to ask questions: paying a cost, resolving one
## chain slot, or resolving one triggered effect. It keeps the state from just
## before the resolution began plus every answer given so far. When a new answer
## arrives, the resolution re-runs from `starting_state` with all the answers, so
## no paused function ever has to be saved (decision for step 1.4).

enum Kind {
	RUNNING_SETUP,
	PAYING_COST,
	RESOLVING_CHAIN_SLOT,
	RESOLVING_TRIGGER,
}

var kind: Kind
## The behaviour being run, with its kind stated explicitly.
var source: BehaviourReference
## Index of the chain slot being paid for or resolved; -1 for setup and triggers.
var chain_slot_index: int
## The player whose setup or trigger this is (for chain slots, the slot's owner).
## For setup this also says which Artist's setup an answer belongs to; setups run
## first player first, so it always matches the artists_set_up count.
var controlling_player: int
## A full GameState.to_dict() taken just before this resolution began. Holds
## hidden information, so views strip it (step 1.1).
var starting_state: Dictionary
## Option indexes chosen so far, in the order the questions were asked.
var answers: Array[int]
## How many of this resolution's events have already been reported. Every run
## re-plays the resolution from its starting state and so produces the identical
## event sequence up to where the previous run stopped; this count is an index
## into that sequence. Each run reports only events at positions from this count
## onward, and the new state the rules return carries the count raised to the
## run's total_event_count, so each event reaches the table exactly once.
## It never exceeds the previous run's total_event_count, and it disappears with
## the record when the resolution finishes (open_resolution becomes null).
var reported_event_count: int


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return every field, keys sorted, `source` as its to_dict().
	assert(false, "not implemented: step 1.1")
	return {}


static func from_dict(data: Dictionary) -> ResolutionRecord:
	# Plain-English implementation:
	# 1. Copy every field; assert on a missing key.
	assert(false, "not implemented: step 1.1")
	return null
