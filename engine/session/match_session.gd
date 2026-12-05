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
	_setup = setup
	_command_log.clear()
	_current = _rules.start_match(setup)
	return _current


func apply(answer: Command) -> StepResult:
	var answered_question: PendingChoice = _current.state.pending_choice
	var result: StepResult = _rules.apply_answer(_current.state, answer)
	if result.rejection == StepResult.Rejection.NONE:
		_command_log.append({"question": answered_question.to_dict(), "answer": answer.to_dict()})
		_current = result
	return result


func current() -> StepResult:
	return _current


func setup() -> MatchSetup:
	return _setup


func command_log() -> Array[Dictionary]:
	var copied_log: Array[Dictionary] = []
	for entry: Dictionary in _command_log:
		copied_log.append(entry.duplicate(true))
	return copied_log


## Starts this (fresh) session from `setup` and applies every logged answer in
## order, returning the result after each one, so callers can compare every step.
## Stops at the first rejected answer, whose result is the last one returned.
func replay(replay_setup: MatchSetup, logged_answers: Array[Dictionary]) -> Array[StepResult]:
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
