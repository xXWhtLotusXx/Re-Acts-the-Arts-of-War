class_name StepResult
extends RefCounted

## What the rules engine returns for every start or answer: the new state, the
## events that happened in this step only, and whether the answer was rejected.
## The next question is state.pending_choice (null once the game is over).

enum Rejection {
	NONE,
	WRONG_PLAYER,
	STALE_CHOICE,
	OPTION_OUT_OF_RANGE,
	GAME_ALREADY_OVER,
	## The answer was valid, but re-running the open resolution did not repeat
	## the run it was given in (an engine fault, reported as an error).
	REPLAY_MISMATCH,
	## The rules couldn't reach a next question (an engine fault, reported as an
	## error). Nothing is applied.
	ENGINE_FAULT,
}

var state: GameState
var events: Array[GameEvent]
var rejection: Rejection


## SHA-256 (hex) of the state, the pending question with its options in order,
## and the events, all serialized together. The repeatability guards compare
## these, because option order and events matter to replays, not just the state.
func fingerprint() -> String:
	# Plain-English implementation:
	# 1. Build {"events": [each event's to_dict()], "rejection": rejection,
	#    "state": state.to_dict()} (the pending question is inside the state).
	# 2. Return SHA-256 hex of var_to_bytes of that dictionary.
	var saved_events: Array[Dictionary] = []
	for event: GameEvent in events:
		saved_events.append(event.to_dict())
	# The pending question, options in order, is part of the saved state.
	var everything: Dictionary = {
		"events": saved_events,
		"rejection": rejection,
		"state": state.to_dict(),
	}
	var hashing: HashingContext = HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(var_to_bytes(everything))
	return hashing.finish().hex_encode()
