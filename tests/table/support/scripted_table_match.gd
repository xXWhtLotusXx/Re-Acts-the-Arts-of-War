class_name ScriptedTableMatch
extends RefCounted

## A live Calligrapher against Dancer match for the table's tests: the real
## MatchCoordinator over in-memory phones, answered by the golden games'
## varied scripted answers, handing out the table's events and view one answer
## at a time, exactly as the composition root receives them.

## Answers after which a match still going is given up on.
const MOST_ANSWERS: int = 2000

var table: TableWithPhones
var _phones: Array[InMemoryConnection] = []
var _answers: VariedScriptedAnswers = VariedScriptedAnswers.new()
var _answers_given: int = 0


func _init(match_seed: int = 20261295) -> void:
	# Plain-English implementation:
	# 1. Build a table with phones on the given seed and start the match
	#    (Calligrapher as player 0, Dancer as player 1).
	assert(false, "not implemented: step 4.2")


## The table's first view, for show_view().
func first_view() -> GameView:
	# Plain-English implementation:
	# 1. Return the coordinator's table view.
	assert(false, "not implemented: step 4.2")
	return null


## Answers the pending question from the right phone. False once the match
## has ended (or MOST_ANSWERS were given).
func answer_once() -> bool:
	# Plain-English implementation:
	# 1. Return false when the match has finished or MOST_ANSWERS were given.
	# 2. Answer through the table's phones with the varied scripted answers
	#    and count it; return true.
	assert(false, "not implemented: step 4.2")
	return false


## The table events since the last call.
func take_events() -> Array[GameEvent]:
	# Plain-English implementation:
	# 1. Return the coordinator's table events.
	assert(false, "not implemented: step 4.2")
	return []


## The table's view now.
func view() -> GameView:
	# Plain-English implementation:
	# 1. Return the coordinator's table view.
	assert(false, "not implemented: step 4.2")
	return null


## Plays the match to its end through a presenter: each answer's events and
## view are presented, then the presenter is advanced until idle. Returns how
## many answers were played.
func play_through(presenter: MatchPresenter) -> int:
	# Plain-English implementation:
	# 1. Show the first view.
	# 2. While answer_once() succeeds, present the events taken with the view
	#    after them, then advance the presenter by a frame at a time (16 ms)
	#    until it is idle, failing after a generous limit.
	# 3. Return the answers given.
	assert(false, "not implemented: step 4.2")
	return 0
