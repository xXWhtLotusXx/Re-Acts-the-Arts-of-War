class_name ScriptedTableMatch
extends RefCounted

## A live Calligrapher against Dancer match for the table's tests: the real
## MatchCoordinator over in-memory phones, answered by the golden games'
## varied scripted answers, handing out the table's events and view one answer
## at a time, exactly as the composition root receives them.

## Answers after which a match still going is given up on.
const MOST_ANSWERS: int = 2000
## One frame of the table's clock.
const FRAME_MILLISECONDS: int = 16
## Frames a presenter may take to show one answer's events before a test
## gives up on it.
const MOST_FRAMES_PER_ANSWER: int = 2000

var table: TableWithPhones
var _phones: Array[InMemoryConnection] = []
var _answers: VariedScriptedAnswers = VariedScriptedAnswers.new()
var _answers_given: int = 0


func _init(match_seed: int = 20261295) -> void:
	# Plain-English implementation:
	# 1. Build a table with phones on the given seed and start the match
	#    (Calligrapher as player 0, Dancer as player 1).
	# 2. Drop the setup's events: the first view already shows them, as the
	#    composition root does.
	table = TableWithPhones.new(null, "a1", match_seed)
	_phones = table.start_match()
	table.coordinator.take_table_events()


## The two phones playing the match.
func phones() -> Array[InMemoryConnection]:
	# Plain-English implementation:
	# 1. Return a copy of the phones.
	return _phones.duplicate()


## The table's first view, for show_view().
func first_view() -> GameView:
	# Plain-English implementation:
	# 1. Return the coordinator's table view.
	return table.coordinator.table_view()


## Answers the pending question from the right phone. False once the match
## has ended (or MOST_ANSWERS were given).
func answer_once() -> bool:
	# Plain-English implementation:
	# 1. Return false when the match has finished or MOST_ANSWERS were given.
	# 2. Answer through the table's phones with the varied scripted answers
	#    and count it; return true.
	if table.coordinator.stage() == MatchCoordinator.Stage.FINISHED or _answers_given >= MOST_ANSWERS:
		return false
	table.answer_by(_answers, _phones)
	_answers_given += 1
	return true


## The table events since the last call.
func take_events() -> Array[GameEvent]:
	# Plain-English implementation:
	# 1. Return the coordinator's table events.
	return table.coordinator.take_table_events()


## The table's view now.
func view() -> GameView:
	# Plain-English implementation:
	# 1. Return the coordinator's table view.
	return table.coordinator.table_view()


## Gives `count` answers, presenting each answer's events and view and
## advancing the presenter until idle. Returns the answers given (fewer when
## the match ends first), or -1 when the presenter never went idle.
func play_answers(presenter: MatchPresenter, count: int) -> int:
	# Plain-English implementation:
	# 1. Up to `count` times: answer once (stop when the match is over),
	#    present the events taken with the view after them, then advance the
	#    presenter a frame at a time until it is idle, giving up after
	#    MOST_FRAMES_PER_ANSWER frames.
	# 2. Return the answers given.
	var given: int = 0
	while given < count and answer_once():
		given += 1
		presenter.present(take_events(), view())
		var frames: int = 0
		while not presenter.is_idle():
			presenter.advance(FRAME_MILLISECONDS)
			frames += 1
			if frames > MOST_FRAMES_PER_ANSWER:
				return -1
	return given


## Plays the match to its end through a presenter: shows the first view, then
## presents every answer's events and view. Returns how many answers were
## played, or -1 when the presenter never went idle.
func play_through(presenter: MatchPresenter) -> int:
	# Plain-English implementation:
	# 1. Show the first view.
	# 2. Play answers until the match ends.
	presenter.show_view(first_view())
	return play_answers(presenter, MOST_ANSWERS)


## As play_through, but the presenter is never given a view to settle on, so
## the screen shows only what the events made of it: a misread event isn't
## repaired. Returns the answers played, or -1 when it never went idle.
func play_through_events_only(presenter: MatchPresenter) -> int:
	# Plain-English implementation:
	# 1. Show the first view.
	# 2. For each answer until the match ends, present its events with no view
	#    after them and advance until idle.
	presenter.show_view(first_view())
	var given: int = 0
	while answer_once():
		given += 1
		presenter.present(take_events(), null)
		var frames: int = 0
		while not presenter.is_idle():
			presenter.advance(FRAME_MILLISECONDS)
			frames += 1
			if frames > MOST_FRAMES_PER_ANSWER:
				return -1
	return given
