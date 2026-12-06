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
	# Plain-English implementation:
	# 1. Keep the rules engine for later use.
	_rules = rules


func start(setup: MatchSetup) -> StepResult:
	# Plain-English implementation:
	# 1. Remember the setup, clear the log, ask the rules to start the match,
	#    keep the result as current, and return it.
	_setup = setup
	_command_log.clear()
	_current = _rules.start_match(setup)
	return _current


func apply(answer: Command) -> StepResult:
	# Plain-English implementation:
	# 1. Ask the rules to apply the answer to the current state.
	# 2. If accepted, log {"question", "answer"} (the question that was pending
	#    before this answer) and keep the result as current.
	# 3. Return the result either way (a rejection leaves current unchanged).
	var answered_question: PendingChoice = _current.state.pending_choice
	var result: StepResult = _rules.apply_answer(_current.state, answer)
	if result.rejection == StepResult.Rejection.NONE:
		_command_log.append({"question": answered_question.to_dict(), "answer": answer.to_dict()})
		_current = result
	return result


func current() -> StepResult:
	# Plain-English implementation:
	# 1. Return the current result.
	return _current


func setup() -> MatchSetup:
	# Plain-English implementation:
	# 1. Return the setup the match was started with.
	return _setup


func command_log() -> Array[Dictionary]:
	# Plain-English implementation:
	# 1. Return a deep copy, so callers can't change the session's log.
	var copied_log: Array[Dictionary] = []
	for entry: Dictionary in _command_log:
		copied_log.append(entry.duplicate(true))
	return copied_log


## Starts this (fresh) session from `setup` and applies every logged answer in
## order, returning the result after each one, so callers can compare every step.
## Stops at the first rejected answer, whose result is the last one returned.
func replay(replay_setup: MatchSetup, logged_answers: Array[Dictionary]) -> Array[StepResult]:
	# Plain-English implementation:
	# 1. start(replay_setup) and keep that first result.
	# 2. For each entry, apply Command.from_dict(entry["answer"]) and keep each
	#    result.
	# 3. If an answer is rejected, report an error and return at once; the
	#    rejected result is the last one returned.
	# 4. Otherwise return every result in order.
	var results: Array[StepResult] = [start(replay_setup)]
	for entry: Dictionary in logged_answers:
		var result: StepResult = apply(Command.from_dict(entry["answer"]))
		results.append(result)
		if result.rejection != StepResult.Rejection.NONE:
			# A log that no longer replays cleanly stops here, rejection included,
			# so the caller sees exactly where it diverged.
			push_error("A replayed log should apply cleanly; answer %d was rejected." % (results.size() - 1))
			return results
	return results
