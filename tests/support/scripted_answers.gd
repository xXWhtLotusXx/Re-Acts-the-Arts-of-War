class_name ScriptedAnswers
extends AnswerPolicy

## The engine's scripted match answers (tests/engine/support/scripted_match.gd).
## - With no chain, start one only while holding 5 or more cards (so a game
##   lasts several turns), otherwise end the Main phase.
## - On a building chain, react with the first card offered.
## - Anything else: an option picked from the question's id.


func answer_for(state: GameState) -> Command:
	# Plain-English implementation:
	# 1. Pick an option from the pending question's id: (id * 7 + 3) modulo the option count.
	# 2. For a play-or-pass question, play the first option while a chain is building or while
	#    the answering player holds 5 or more cards; otherwise pass (the last option).
	# 3. Return a command answering the question with that option.
	var question: PendingChoice = state.pending_choice
	var option_index: int = (question.choice_id * 7 + 3) % question.options.size()
	if question.kind == PendingChoice.Kind.PLAY_OR_PASS:
		var pass_index: int = question.options.size() - 1
		var holds_enough: bool = state.players[question.answering_player].hand.size() >= 5
		option_index = 0 if not state.chain.is_empty() or holds_enough else pass_index
	return Command.new(question.answering_player, question.choice_id, option_index)
