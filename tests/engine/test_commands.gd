extends GutTest

## Requirements for answering questions (step 1.2).

var _composition: EngineTestComposition = EngineTestComposition.new()
var _examples: StateExamples = StateExamples.new()
var _formatter: CommandLogFormatter = CommandLogFormatter.new()


## Player 1's setup asks two zone questions, then summons nothing.
class TwoQuestionSetup extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing: this effect has no cost to pay.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Offer zones (0, 1), (1, 1) and (2, 1).
		# 2. Ask the controlling player to choose a first zone, then a second zone.
		var zones: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]
		context.choose_zone(context.controlling_player(), zones, "First zone?")
		context.choose_zone(context.controlling_player(), zones, "Second zone?")


# Requirement: an answer from the wrong player is rejected and changes nothing.
func test_answer_from_the_wrong_player_is_rejected() -> void:
	# Given a question for Player 1
	var rules: RulesEngine = _composition.build_rules_engine(_catalog())
	var state: GameState = rules.start_match(_setup()).state
	var fingerprint_before: String = state.fingerprint()
	assert_eq(state.pending_choice.answering_player, 0, "Player 1 should be asked first.")

	# When Player 2 answers it
	var result: StepResult = rules.apply_answer(state, Command.new(1, state.pending_choice.choice_id, 0))

	# Then the result is rejected as WRONG_PLAYER, with no events
	assert_eq(result.rejection, StepResult.Rejection.WRONG_PLAYER, "Player 2 can't answer Player 1's question.")
	assert_eq(result.events.size(), 0, "A rejected answer should produce no events.")
	# And the returned state's fingerprint equals the original's
	assert_eq(result.state.fingerprint(), fingerprint_before, "A rejected answer should change nothing.")


# Requirement: a rejected answer in the middle of a resolution leaves the open
# record, the pending question and the event count exactly as they were.
func test_rejected_answer_mid_resolution_changes_nothing() -> void:
	# Given a resolution (Player 1's setup) paused on its second question
	var rules: RulesEngine = _composition.build_rules_engine(_catalog())
	var started: StepResult = rules.start_match(_setup())
	var state: GameState = rules.apply_answer(started.state, Command.new(0, started.state.pending_choice.choice_id, 1)).state
	assert_eq(state.pending_choice.prompt, "Second zone?", "The setup should be paused on its second question.")
	var resolution_before: Dictionary = state.open_resolution.to_dict()
	var question_before: Dictionary = state.pending_choice.to_dict()
	var fingerprint_before: String = state.fingerprint()

	# When an out-of-range answer arrives
	var result: StepResult = rules.apply_answer(state, Command.new(0, state.pending_choice.choice_id, 3))

	# Then it is rejected, and the open resolution (answers and
	#   reported_event_count included), pending question and fingerprint are as before
	assert_eq(result.rejection, StepResult.Rejection.OPTION_OUT_OF_RANGE, "Option 3 of 3 should be out of range.")
	assert_eq(result.state.open_resolution.to_dict(), resolution_before, "The open resolution should be untouched.")
	assert_eq(result.state.pending_choice.to_dict(), question_before, "The pending question should be untouched.")
	assert_eq(result.state.fingerprint(), fingerprint_before, "Nothing should change.")


# Requirement: an answer to an old question is rejected.
func test_answer_to_a_stale_question_is_rejected() -> void:
	# Given a question with choice_id N
	var rules: RulesEngine = _composition.build_rules_engine(_catalog())
	var state: GameState = rules.start_match(_setup()).state
	var fingerprint_before: String = state.fingerprint()

	# When an answer arrives for choice_id N - 1
	var result: StepResult = rules.apply_answer(state, Command.new(0, state.pending_choice.choice_id - 1, 0))

	# Then the result is rejected as STALE_CHOICE and the state is unchanged
	assert_eq(result.rejection, StepResult.Rejection.STALE_CHOICE, "An answer to an older question should be stale.")
	assert_eq(result.state.fingerprint(), fingerprint_before, "Nothing should change.")


# Requirement: an option index outside the options is rejected.
func test_out_of_range_option_is_rejected() -> void:
	# Given a question with 3 options
	var rules: RulesEngine = _composition.build_rules_engine(_catalog())
	var state: GameState = rules.start_match(_setup()).state
	assert_eq(state.pending_choice.options.size(), 3, "The first setup question should have 3 options.")
	var fingerprint_before: String = state.fingerprint()

	# When answers arrive with option_index -1 and 3
	for option_index: int in [-1, 3]:
		var result: StepResult = rules.apply_answer(state, Command.new(0, state.pending_choice.choice_id, option_index))
		# Then both are rejected as OPTION_OUT_OF_RANGE and the state is unchanged
		assert_eq(result.rejection, StepResult.Rejection.OPTION_OUT_OF_RANGE, "Option %d should be out of range." % option_index)
		assert_eq(result.state.fingerprint(), fingerprint_before, "Nothing should change.")
	# And option 2, the last one, is accepted
	assert_eq(rules.apply_answer(state, Command.new(0, state.pending_choice.choice_id, 2)).rejection, StepResult.Rejection.NONE,
			"The last option should be accepted.")


# Requirement: after the game ends, answers are rejected.
func test_answer_after_game_over_is_rejected() -> void:
	# Given a finished match
	var finished: GameState = _examples.two_player_state()
	finished.outcome = GameState.Outcome.PLAYER_ONE_WINS
	finished.phase = Phase.Kind.GAME_OVER
	finished.pending_choice = null

	# When any answer arrives
	var result: StepResult = _composition.build_rules_engine(_catalog()).apply_answer(finished, Command.new(0, 0, 0))

	# Then it is rejected as GAME_ALREADY_OVER
	assert_eq(result.rejection, StepResult.Rejection.GAME_ALREADY_OVER, "No answer should be accepted once the game is over.")


# Requirement: the debug formatter prints answers by value (decision C).
func test_log_formatter_prints_answers_by_value() -> void:
	# Given a logged CHOOSE_ZONE question for Player 2 whose option 1 is zone
	#   (3, 4), prompt "Choose a zone containing a Scale", answered with index 1
	var question: PendingChoice = PendingChoice.new()
	question.choice_id = 42
	question.answering_player = 1
	question.kind = PendingChoice.Kind.CHOOSE_ZONE
	question.prompt = "Choose a zone containing a Scale"
	question.options.assign([_examples.option({"zone": Vector2i(1, 1)}, "Zone (1, 1)"), _examples.option({"zone": Vector2i(3, 4)}, "Zone (3, 4)")])
	var entry: Dictionary = {"question": question.to_dict(), "answer": Command.new(1, 42, 1).to_dict()}

	# When the entry is formatted as entry 42
	var line: String = _formatter.format_entry(42, entry)

	# Then the line reads exactly:
	#   #42 Player 2 CHOOSE_ZONE -> (3, 4) "Choose a zone containing a Scale"
	assert_eq(line, "#42 Player 2 CHOOSE_ZONE -> (3, 4) \"Choose a zone containing a Scale\"", "The answer should print by value.")


# Requirement: the formatter prints a whole match, setup first.
func test_log_formatter_prints_setup_then_numbered_answers() -> void:
	# Given a setup and a log of 3 answers
	var scripted: ScriptedMatch = ScriptedMatch.new()
	var session: MatchSession = MatchSession.new(_composition.build_rules_engine(scripted.catalog()))
	var setup: MatchSetup = scripted.setup(81723)
	session.start(setup)
	for answer_number: int in range(3):
		var result: StepResult = session.apply(scripted.answer_for(session.current().state))
		assert_eq(result.rejection, StepResult.Rejection.NONE, "The scripted answers should be accepted.")

	# When the whole log is formatted
	var lines: PackedStringArray = _formatter.format_log(setup, session.command_log()).split("\n")

	# Then line 1 names both Artists and the seed
	assert_eq(lines[0], "SETUP scripted_first vs scripted_second, seed 81723, first player COIN_FLIP", "The setup should come first.")
	# And lines 2 to 4 start with "#1 ", "#2 " and "#3 "
	assert_eq(lines.size(), 4, "There should be one line per answer after the setup.")
	for answer_number: int in range(1, 4):
		assert_true(lines[answer_number].begins_with("#%d " % answer_number), "Line %d should be answer #%d: %s" % [answer_number + 1, answer_number, lines[answer_number]])


# --- Helpers ---

func _catalog() -> InlineCardCatalog:
	# Plain-English implementation:
	# 1. Create an empty inline catalog with the two plain Artists.
	# 2. Give the first Artist the two-question setup.
	# 3. Add the first and second cards, each doing nothing, with 30 copies each.
	# 4. Return the catalog.
	var catalog: InlineCardCatalog = InlineCardCatalog.new()
	catalog.add_artist(_composition.plain_artist(&"first_artist", &"first_card"))
	catalog.add_artist(_composition.plain_artist(&"second_artist", &"second_card"))
	catalog.artist(&"first_artist").setup_behaviour = TwoQuestionSetup.new()
	for card_id: StringName in [&"first_card", &"second_card"]:
		var card: CardDefinition = _examples.card_with_effect(card_id, DoNothingEffect.new())
		card.copies = 30
		catalog.add_card(card)
	return catalog


func _setup() -> MatchSetup:
	# Plain-English implementation:
	# 1. Return a match setup of the two Artists with seed 7 and Player 1 going first.
	return MatchSetup.new(&"first_artist", &"second_artist", 7, RuleSettings.new(RuleSettings.FirstPlayerSelection.PLAYER_ONE))
