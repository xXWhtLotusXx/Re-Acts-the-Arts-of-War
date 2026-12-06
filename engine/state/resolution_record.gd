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
## A fingerprint of every question this resolution has asked, in order. A re-run
## must ask the same questions in the same order; if one differs, the re-run
## reports a mismatch instead of applying an answer to the wrong question.
var asked_choice_fingerprints: Array[String]
## How many of this resolution's events have already been reported. Every run
## re-plays the resolution from its starting state and so produces the identical
## event sequence up to where the previous run stopped; this count is an index
## into that sequence. Each run reports only events at positions from this count
## onward, and the new state the rules return carries the count raised to the
## run's total_event_count, so each event reaches the table exactly once.
## It never exceeds the previous run's total_event_count, and it disappears with
## the record when the resolution finishes (open_resolution becomes null).
var reported_event_count: int
## A fingerprint of the events already reported (the first reported_event_count
## of them). A re-run must produce exactly those events again before reporting
## new ones; matching questions alone don't prove that, since an event can change
## without any question changing.
var reported_events_fingerprint: String
## For a RESOLVING_TRIGGER record, the event that fired the passive, kept so
## every re-run reads the same event; null for every other kind.
var triggering_event: GameEvent


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return every field, keys sorted, `source` and `triggering_event` as their
	#    to_dict() (null when there is no triggering event).
	return {
		"answers": answers.duplicate(),
		"asked_choice_fingerprints": asked_choice_fingerprints.duplicate(),
		"chain_slot_index": chain_slot_index,
		"controlling_player": controlling_player,
		"kind": kind,
		"reported_event_count": reported_event_count,
		"reported_events_fingerprint": reported_events_fingerprint,
		"source": source.to_dict(),
		"starting_state": starting_state.duplicate(true),
		"triggering_event": null if triggering_event == null else triggering_event.to_dict(),
	}


static func from_dict(data: Dictionary) -> ResolutionRecord:
	# Plain-English implementation:
	# 1. Copy every field, rebuilding `source` with BehaviourReference.from_dict
	#    and `triggering_event` with GameEvent.from_dict (or null); a missing key
	#    stops with a script error.
	var record: ResolutionRecord = ResolutionRecord.new()
	record.answers.assign(data["answers"])
	record.asked_choice_fingerprints.assign(data["asked_choice_fingerprints"])
	record.chain_slot_index = data["chain_slot_index"]
	record.controlling_player = data["controlling_player"]
	record.kind = data["kind"]
	record.reported_event_count = data["reported_event_count"]
	record.reported_events_fingerprint = data["reported_events_fingerprint"]
	record.source = BehaviourReference.from_dict(data["source"])
	record.starting_state = (data["starting_state"] as Dictionary).duplicate(true)
	var saved_event: Variant = data["triggering_event"]
	record.triggering_event = null if saved_event == null else GameEvent.from_dict(saved_event)
	return record
