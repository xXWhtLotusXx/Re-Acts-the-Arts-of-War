class_name MatchSession
extends RefCounted

## Holds one match in progress: the current result and the log of every question
## and answer. A match is fully defined by its setup plus that log, so replaying
## the log reproduces every state exactly.

var _rules: RulesEngine
var _setup: MatchSetup
var _current: StepResult
## One entry per accepted answer: {"question": PendingChoice.to_dict(),
## "answer": Command.to_dict()}. The question is kept so the debug formatter can
## print answers by value without re-running anything.
var _command_log: Array[Dictionary]


func _init(rules: RulesEngine) -> void:
	_rules = rules


func start(setup: MatchSetup) -> StepResult:
	# Plain-English implementation:
	# 1. Remember the setup, clear the log, ask the rules to start the match,
	#    keep the result as current, and return it.
	assert(false, "not implemented: step 1.2")
	return null


func apply(answer: Command) -> StepResult:
	# Plain-English implementation:
	# 1. Ask the rules to apply the answer to the current state.
	# 2. If accepted, log {"question", "answer"} (the question that was pending
	#    before this answer) and keep the result as current.
	# 3. Return the result either way (a rejection leaves current unchanged).
	assert(false, "not implemented: step 1.2")
	return null


func current() -> StepResult:
	return _current


func setup() -> MatchSetup:
	return _setup


func command_log() -> Array[Dictionary]:
	# Plain-English implementation:
	# 1. Return a deep copy, so callers can't change the session's log.
	assert(false, "not implemented: step 1.2")
	return []


## Starts this (fresh) session from `setup` and applies every logged answer in
## order, returning the result after each one, so callers can compare every step.
func replay(replay_setup: MatchSetup, logged_answers: Array[Dictionary]) -> Array[StepResult]:
	# Plain-English implementation:
	# 1. start(replay_setup) and keep that first result.
	# 2. For each entry, apply Command.from_dict(entry["answer"]) and keep each
	#    result; assert none is rejected (a replayed log must apply cleanly).
	# 3. Return every result in order.
	assert(false, "not implemented: step 1.6")
	return []
