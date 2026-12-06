class_name VariedScriptedAnswers
extends AnswerPolicy

## The golden game's answers: like the engine's scripted answers, but a play is
## chosen by rotating through every play on offer (hand cards, Ability cards,
## Summons), so the game reaches every card, not just the first one offered.
## - With no chain, start one while holding 5 or more cards, or on two
##   questions out of three (by the question's id); otherwise end the Main
##   phase. Every Ability card exhausts its unit and hand cards run out, so the
##   phase still ends.
## - On a building chain, react on two questions out of three.
## - Any other question: an option picked from the question's id.


func answer_for(state: GameState) -> Command:
	# Plain-English implementation:
	# 1. Pick an option from the pending question's id: (id * 7 + 3) modulo the
	#    option count.
	# 2. For a play-or-pass question with at least one play: play when holding 5
	#    or more cards or when the id isn't a multiple of 3, choosing the play at
	#    (id * 7 + 3) modulo the number of plays; otherwise pass (the last
	#    option).
	# 3. Return a command answering the question with that option.
	var question: PendingChoice = state.pending_choice
	var option_index: int = (question.choice_id * 7 + 3) % question.options.size()
	if question.kind == PendingChoice.Kind.PLAY_OR_PASS:
		var pass_index: int = question.options.size() - 1
		var holds_enough: bool = state.players[question.answering_player].hand.size() >= 5
		var wants_to_play: bool = holds_enough or question.choice_id % 3 != 0
		option_index = pass_index
		if pass_index > 0 and wants_to_play:
			option_index = (question.choice_id * 7 + 3) % pass_index
	return Command.new(question.answering_player, question.choice_id, option_index)
