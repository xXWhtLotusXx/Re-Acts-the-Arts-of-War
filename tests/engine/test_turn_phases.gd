extends GutTest

## Requirements for the turn structure (step 1.2): start of turn, Masterpiece,
## Draw, Main, End. Most tests start a phase from a hand-built state and let the
## real phase rules carry it to the next question.

var _composition: EngineTestComposition = EngineTestComposition.new()
var _examples: StateExamples = StateExamples.new()
var _catalog: InlineCardCatalog


## Fires on TURN_STARTED; its owner adds 1 of their own token to (0, 0) (Ink for
## Player 1, a Scale for Player 2), so the order the passives ran in shows.
class MarksTurnStart extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, _owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Fire on every turn-started event.
		return event.kind == GameEvent.Kind.TURN_STARTED

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new effect that adds its owner's token to (0, 0).
		return AddMyTokenToTheCorner.new()


class AddMyTokenToTheCorner extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing; this effect has no cost.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Add 1 token to zone (0, 0): Ink if the controlling player is Player 1, otherwise
		#    a Scale.
		context.add_tokens_to_zone(Vector2i(0, 0), &"ink" if context.controlling_player() == 0 else &"scale", 1)


## Fires on TURN_ENDING; places a "refreshed" tile in (4, 5) only if every unit
## is refreshed when it runs.
class ChecksUnitsAtTurnEnd extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Fire only on a turn-ending event, and only for Player 1's passive.
		return event.kind == GameEvent.Kind.TURN_ENDING and owner_player == 0

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new effect that marks (4, 5) if every unit is refreshed.
		return MarkIfAllRefreshed.new()


class MarkIfAllRefreshed extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing; this effect has no cost.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Look through every unit; if any is exhausted, stop without placing anything.
		# 2. Otherwise place a "refreshed" tile in zone (4, 5).
		for board_unit: Unit in context.units():
			if board_unit.is_exhausted:
				return
		context.place_zone_tile(Vector2i(4, 5), &"refreshed")


## Fires on TURN_STARTED; its owner chooses yes or no, and on yes adds a Scale
## to (0, 0).
class AsksAtTurnStart extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, _owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Fire on every turn-started event.
		return event.kind == GameEvent.Kind.TURN_STARTED

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new effect that may add a Scale.
		return MaybeAddScale.new()


class MaybeAddScale extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing; this effect has no cost.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Ask the controlling player yes or no whether to add a Scale.
		# 2. On yes, add 1 Scale to zone (0, 0).
		if context.choose_yes_or_no(context.controlling_player(), "Add a Scale?"):
			context.add_tokens_to_zone(Vector2i(0, 0), &"scale", 1)


## Fires when its owner Ascends; places a "crowned" tile in (4, 0).
class MarksAscension extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Fire only on an Artist-ascended event whose player is this passive's owner.
		return event.kind == GameEvent.Kind.ARTIST_ASCENDED and event.public_details["player"] == owner_player

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new effect that places a crown tile.
		return PlaceCrown.new()


class PlaceCrown extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing; this effect has no cost.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Place a "crowned" tile in zone (4, 0).
		context.place_zone_tile(Vector2i(4, 0), &"crowned")


## An Intention: "End my turn."
class EndMyTurn extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing; this effect has no cost.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. End the current turn.
		context.end_turn()


# Requirement: start-of-turn effects resolve before the Masterpiece phase, the
# Turn Player's first (rulebook).
func test_start_of_turn_effects_resolve_turn_player_first() -> void:
	# Given both Artists have a start-of-turn passive that marks its owner
	_catalog.artist(&"first_artist").passive_triggers.assign([MarksTurnStart.new()])
	_catalog.artist(&"first_artist").token_pool[&"ink"] = 5
	_catalog.artist(&"second_artist").passive_triggers.assign([MarksTurnStart.new()])
	_catalog.artist(&"second_artist").token_pool[&"scale"] = 5
	# And turn 2 is about to start, Player 2 the Turn Player
	var state: GameState = _state_at(Phase.Kind.START_OF_TURN, 1)
	state.turn_number = 2

	# When the rules advance
	var events: Array[GameEvent] = []
	state = _composition.build_phase_rules(_catalog).advance_until_question(state, events)

	# Then Player 2's passive runs, then Player 1's, then the Masterpiece question
	assert_eq(_described(events, [GameEvent.Kind.TURN_STARTED, GameEvent.Kind.TOKENS_ADDED]), [
		["TURN_STARTED", {"player": 1, "turn_number": 2}],
		["TOKENS_ADDED", {"zone": Vector2i(0, 0), "token": &"scale", "count": 1}],
		["TOKENS_ADDED", {"zone": Vector2i(0, 0), "token": &"ink", "count": 1}],
	], "The Turn Player's start-of-turn passive should resolve first.")
	assert_eq(state.pending_choice.kind, PendingChoice.Kind.PROGRESS_MASTERPIECE, "The Masterpiece question should come after.")


# Requirement: queued passives resolve one at a time; when the first pauses on
# a question, the next still resolves after the answer.
func test_second_queued_passive_resolves_after_the_first_one_pauses() -> void:
	# Given Player 2 (the Turn Player) has a start-of-turn passive that asks, and
	#   Player 1 has one that marks the corner
	_catalog.artist(&"second_artist").passive_triggers.assign([AsksAtTurnStart.new()])
	_catalog.artist(&"second_artist").token_pool[&"scale"] = 5
	_catalog.artist(&"first_artist").passive_triggers.assign([MarksTurnStart.new()])
	_catalog.artist(&"first_artist").token_pool[&"ink"] = 5
	var state: GameState = _state_at(Phase.Kind.START_OF_TURN, 1)
	var rules: RulesEngine = _composition.build_rules_engine(_catalog)
	state = _composition.build_phase_rules(_catalog).advance_until_question(state, [] as Array[GameEvent])

	# When Player 2's passive pauses on its question
	assert_eq(state.pending_choice.kind, PendingChoice.Kind.CHOOSE_YES_OR_NO, "Player 2's passive should ask first.")
	assert_eq(state.queued_triggers.size(), 1, "Player 1's passive should still be waiting.")
	# And Player 2 answers yes
	var answered: StepResult = rules.apply_answer(state, Command.new(1, state.pending_choice.choice_id, 0))

	# Then Player 2's Scale lands, then Player 1's passive runs, then the
	#   Masterpiece question comes
	assert_eq(_described(answered.events, [GameEvent.Kind.TOKENS_ADDED]), [
		["TOKENS_ADDED", {"zone": Vector2i(0, 0), "token": &"scale", "count": 1}],
		["TOKENS_ADDED", {"zone": Vector2i(0, 0), "token": &"ink", "count": 1}],
	], "The second passive should resolve after the first one's answer.")
	assert_eq(answered.state.pending_choice.kind, PendingChoice.Kind.PROGRESS_MASTERPIECE, "The Masterpiece phase should follow.")


# Requirement: an Ascension in the Masterpiece phase fires passives, which
# resolve before the Draw phase.
func test_masterpiece_phase_ascension_fires_passives_before_the_draw() -> void:
	# Given Player 1 (the Turn Player) is one card from completing their mural,
	#   with a passive that marks their Ascension
	_catalog.artist(&"first_artist").passive_triggers.assign([MarksAscension.new()])
	var state: GameState = _state_at(Phase.Kind.MASTERPIECE, 0)
	_set_zone(state, [[0, 0], [0, 1], [-1, -1], [-1, -1], [-1, -1]])
	state.players[0].masterpiece_supply.assign([2])
	state = _composition.build_phase_rules(_catalog).advance_until_question(state, [] as Array[GameEvent])
	var place_in_slot_two: int = -1
	for option_index: int in range(state.pending_choice.options.size()):
		if state.pending_choice.options[option_index].value.get("slot") == 2:
			place_in_slot_two = option_index

	# When Player 1 places their last card in slot 2
	var answered: StepResult = _composition.build_rules_engine(_catalog).apply_answer(state, Command.new(0, state.pending_choice.choice_id, place_in_slot_two))

	# Then they Ascend, the passive resolves, and only then does anyone draw
	assert_eq(_described(answered.events, [GameEvent.Kind.ARTIST_ASCENDED, GameEvent.Kind.ZONE_TILE_PLACED, GameEvent.Kind.CARD_DRAWN]).slice(0, 3), [
		["ARTIST_ASCENDED", {"player": 0, "completed_slots": [0, 1, 2] as Array[int]}],
		["ZONE_TILE_PLACED", {"zone": Vector2i(4, 0), "tile": &"crowned"}],
		["CARD_DRAWN", {"player": 0}],
	], "The Ascension passive should resolve before the Draw phase.")


# Requirement: the first player skips their Masterpiece phase on turn 1, and
# the second player's first turn has one.
func test_first_player_skips_masterpiece_on_their_first_turn() -> void:
	# Given a new match with Player 1 going first
	var rules: RulesEngine = _composition.build_rules_engine(_catalog)

	# When the rules advance to the first question
	var started: StepResult = rules.start_match(MatchSetup.new(&"first_artist", &"second_artist", 5, RuleSettings.new(RuleSettings.FirstPlayerSelection.PLAYER_ONE)))

	# Then the question is not a PROGRESS_MASTERPIECE question: it's Player 1's Main phase
	assert_eq(started.state.pending_choice.kind, PendingChoice.Kind.PLAY_OR_PASS, "Turn 1 should skip the Masterpiece phase.")
	assert_eq(started.state.phase, Phase.Kind.MAIN, "Turn 1 should go straight to the Main phase.")

	# And when Player 1 ends turn 1, Player 2's first turn asks the Masterpiece question
	var question: PendingChoice = started.state.pending_choice
	var turn_two: StepResult = rules.apply_answer(started.state, Command.new(0, question.choice_id, question.options.size() - 1))
	assert_eq(turn_two.state.pending_choice.kind, PendingChoice.Kind.PROGRESS_MASTERPIECE, "Turn 2 should have a Masterpiece phase.")
	assert_eq(turn_two.state.pending_choice.answering_player, 1, "Player 2 should be asked.")


# Requirement: placing a Masterpiece card into an empty slot is required when
# possible (ruling R10), so that question has no "do nothing" option.
func test_masterpiece_placement_offers_no_do_nothing_option() -> void:
	# Given turn 2, an empty slot, and cards in the Turn Player's supply
	var state: GameState = _state_at(Phase.Kind.MASTERPIECE, 1)
	state.turn_number = 2

	# When the Masterpiece phase asks its question
	state = _composition.build_phase_rules(_catalog).advance_until_question(state, [] as Array[GameEvent])

	# Then every option places a card; none is "do nothing"
	assert_eq(state.pending_choice.kind, PendingChoice.Kind.PROGRESS_MASTERPIECE, "The Masterpiece phase should ask.")
	for option: ChoiceOption in state.pending_choice.options:
		assert_eq(option.value["progress"], MasterpieceRules.Progress.PLACE, "Every option should place a card.")


# Requirement: replacing and swapping are optional ("you may", rulebook).
func test_masterpiece_replace_and_swap_offer_do_nothing() -> void:
	# Given a full Masterpiece zone and a card in the Turn Player's supply
	var replacing: GameState = _state_at(Phase.Kind.MASTERPIECE, 0)
	replacing.turn_number = 3
	_set_zone(replacing, [[1, 0], [0, 0], [1, 1], [0, 1], [1, 2]])
	replacing.players[0].masterpiece_supply.assign([2])
	replacing.players[1].masterpiece_supply.assign([])
	var phase_rules: PhaseRules = _composition.build_phase_rules(_catalog)

	# When the Masterpiece phase asks its question
	replacing = phase_rules.advance_until_question(replacing, [] as Array[GameEvent])

	# Then "do nothing" is among the options
	assert_true(_offers_do_nothing(replacing.pending_choice), "Replacing is optional, so doing nothing should be offered.")

	# And given instead all three of the player's cards already placed
	var swapping: GameState = _state_at(Phase.Kind.MASTERPIECE, 0)
	swapping.turn_number = 3
	_set_zone(swapping, [[0, 1], [0, 0], [-1, -1], [0, 2], [-1, -1]])
	swapping.players[0].masterpiece_supply.assign([])
	swapping = phase_rules.advance_until_question(swapping, [] as Array[GameEvent])
	# Then "do nothing" is again among the options
	assert_true(_offers_do_nothing(swapping.pending_choice), "Swapping is optional, so doing nothing should be offered.")


# Requirement: both players draw each Draw phase, the Turn Player first.
func test_both_players_draw_with_the_turn_player_first() -> void:
	# Given a turn where Player 2 is the Turn Player and both have decks
	var state: GameState = _state_at(Phase.Kind.DRAW, 1)

	# When the Draw phase runs
	var events: Array[GameEvent] = []
	state = _composition.build_phase_rules(_catalog).advance_until_question(state, events)

	# Then the CARD_DRAWN events are Player 2's, then Player 1's
	assert_eq(_described(events, [GameEvent.Kind.CARD_DRAWN]), [
		["CARD_DRAWN", {"player": 1}],
		["CARD_DRAWN", {"player": 0}],
	], "The Turn Player should draw first.")
	assert_eq(state.phase, Phase.Kind.MAIN, "The Main phase should follow.")


# Requirement: a draw at the hand limit of 6 simply fails.
func test_draw_at_hand_limit_fails_without_losing_the_card() -> void:
	# Given Player 1 holds 6 cards with 20 in the deck
	var state: GameState = _state_at(Phase.Kind.DRAW, 0)
	state.players[0].hand.assign(_cards(6))
	state.players[0].deck.assign(_cards(20))

	# When the Draw phase runs
	var events: Array[GameEvent] = []
	state = _composition.build_phase_rules(_catalog).advance_until_question(state, events)

	# Then Player 1 still holds 6 cards and 20 remain in the deck
	assert_eq([state.players[0].hand.size(), state.players[0].deck.size()], [6, 20], "A draw at the hand limit should take nothing.")
	# And a DRAW_FAILED_HAND_FULL event names Player 1
	assert_eq(_described(events, [GameEvent.Kind.DRAW_FAILED_HAND_FULL]), [["DRAW_FAILED_HAND_FULL", {"player": 0}]],
			"The failed draw should be reported for Player 1.")


# Requirement: drawing from an empty deck loses the game immediately.
func test_drawing_from_an_empty_deck_loses() -> void:
	# Given Player 2 has an empty deck and fewer than 6 cards
	var state: GameState = _state_at(Phase.Kind.DRAW, 0)
	state.players[1].deck.clear()

	# When the Draw phase runs
	state = _composition.build_phase_rules(_catalog).advance_until_question(state, [] as Array[GameEvent])

	# Then the outcome is PLAYER_ONE_WINS and no question is pending
	assert_eq(state.outcome, GameState.Outcome.PLAYER_ONE_WINS, "Drawing from an empty deck should lose.")
	assert_eq(state.phase, Phase.Kind.GAME_OVER, "The game should be over.")
	assert_null(state.pending_choice, "Nothing should be asked once the game is over.")


# Requirement: an Artist without a deck never loses for being unable to draw (ruling R4).
func test_artist_without_a_deck_does_not_lose_when_drawing() -> void:
	# Given Player 2's Artist has no deck
	var state: GameState = _state_at(Phase.Kind.DRAW, 0)
	state.players[1].has_deck = false
	state.players[1].deck.clear()

	# When the Draw phase runs
	var events: Array[GameEvent] = []
	state = _composition.build_phase_rules(_catalog).advance_until_question(state, events)

	# Then the match is still in progress
	assert_eq(state.outcome, GameState.Outcome.IN_PROGRESS, "Having no deck should not lose the game.")
	assert_eq(state.phase, Phase.Kind.MAIN, "The turn should carry on to the Main phase.")
	# And the draw is announced for the Artist's passive to replace
	assert_eq(_described(events, [GameEvent.Kind.CARD_DRAWN, GameEvent.Kind.DRAW_REPLACED]), [
		["CARD_DRAWN", {"player": 0}],
		["DRAW_REPLACED", {"player": 1}],
	], "Player 2's draw should be reported as replaced, for their passive to act on.")


# Requirement: the End phase refreshes every exhausted unit of both players,
# then resolves end-of-turn effects, then passes the turn (ruling Q3).
func test_end_phase_refreshes_then_resolves_end_of_turn_effects_then_passes_turn() -> void:
	# Given exhausted units for both players and an end-of-turn passive that
	#   marks whether every unit was refreshed when it ran
	_catalog.artist(&"first_artist").passive_triggers.assign([ChecksUnitsAtTurnEnd.new()])
	var state: GameState = _state_at(Phase.Kind.MAIN, 0)
	state.turn_number = 3
	state.units[1].is_exhausted = true
	state.units[2].is_exhausted = true
	state = _composition.build_phase_rules(_catalog).advance_until_question(state, [] as Array[GameEvent])

	# When the Turn Player passes with an empty chain
	var question: PendingChoice = state.pending_choice
	var after: StepResult = _composition.build_rules_engine(_catalog).apply_answer(state, Command.new(0, question.choice_id, question.options.size() - 1))

	# Then every unit is refreshed, and the passive saw them refreshed
	assert_false(after.state.units[1].is_exhausted or after.state.units[2].is_exhausted, "Every unit should be refreshed.")
	assert_eq(after.state.board.zone_tiles.get(Vector2i(4, 5)), &"refreshed", "The end-of-turn passive should run after the refresh.")
	# And the other player is now the Turn Player and turn_number went up by 1
	assert_eq(after.state.turn_player, 1, "Player 2 should be the Turn Player.")
	assert_eq(after.state.turn_number, 4, "The turn number should go up by 1.")
	assert_eq(_described(after.events, [GameEvent.Kind.UNIT_REFRESHED, GameEvent.Kind.TURN_ENDING, GameEvent.Kind.ZONE_TILE_PLACED, GameEvent.Kind.TURN_STARTED]), [
		["UNIT_REFRESHED", {"unit_id": 1}],
		["UNIT_REFRESHED", {"unit_id": 2}],
		["TURN_ENDING", {"player": 0, "turn_number": 3}],
		["ZONE_TILE_PLACED", {"zone": Vector2i(4, 5), "tile": &"refreshed"}],
		["TURN_STARTED", {"player": 1, "turn_number": 4}],
	], "Refresh, then end-of-turn effects, then the next turn.")


# Requirement: an effect that ends the turn sends the match to the End phase
# once the chain has resolved, instead of asking the Turn Player again
# (for example Sheathing Respite).
func test_effect_ending_the_turn_skips_the_rest_of_the_main_phase() -> void:
	# Given Player 1 holds an "end my turn" Intention in their Main phase
	_catalog.add_card(_examples.card_with_effect(&"respite", EndMyTurn.new()))
	var rules: RulesEngine = _composition.build_rules_engine(_catalog)
	var state: GameState = _state_at(Phase.Kind.MAIN, 0)
	state.players[0].hand.assign([&"respite"])
	state = _composition.build_phase_rules(_catalog).advance_until_question(state, [] as Array[GameEvent])

	# When Player 1 plays it and both players pass
	var result: StepResult = rules.apply_answer(state, Command.new(0, state.pending_choice.choice_id, 0))
	result = rules.apply_answer(result.state, Command.new(1, result.state.pending_choice.choice_id, result.state.pending_choice.options.size() - 1))
	result = rules.apply_answer(result.state, Command.new(0, result.state.pending_choice.choice_id, result.state.pending_choice.options.size() - 1))

	# Then the turn passes to Player 2 without Player 1 being asked again
	assert_eq(result.state.turn_player, 1, "Ending the turn should pass it to Player 2.")
	assert_eq(result.state.pending_choice.kind, PendingChoice.Kind.PROGRESS_MASTERPIECE, "Player 2's turn should begin.")
	assert_eq(_described(result.events, [GameEvent.Kind.CHAIN_CLEARED, GameEvent.Kind.TURN_ENDING, GameEvent.Kind.TURN_STARTED]), [
		["CHAIN_CLEARED", {}],
		["TURN_ENDING", {"player": 0, "turn_number": 2}],
		["TURN_STARTED", {"player": 1, "turn_number": 3}],
	], "The chain should clear, then the turn should end and the next begin.")


# Requirement: every answer in the Main phase leads to a next question:
# through a cost question, a reaction, a pass on a building chain, both
# passes, a question asked while a slot resolves, and the cleared chain.
func test_every_main_phase_answer_leads_to_the_next_question() -> void:
	# Given the scripted match's cards: Player 1 holds a strike (its cost targets,
	#   and it asks "strike twice?" as it resolves), Player 2 a dodge (its cost
	#   asks a direction, and it asks "one more space?" after moving)
	var scripted: ScriptedMatch = ScriptedMatch.new()
	var catalog: InlineCardCatalog = scripted.catalog()
	var state: GameState = _state_at(Phase.Kind.MAIN, 0)
	state.players[0].artist_id = ScriptedMatch.FIRST_ARTIST
	state.players[1].artist_id = ScriptedMatch.SECOND_ARTIST
	state.units[1].definition_id = ScriptedMatch.FIRST_ARTIST
	state.units[2].definition_id = ScriptedMatch.SECOND_ARTIST
	state.players[0].hand.assign([ScriptedMatch.STRIKE])
	state.players[1].hand.assign([ScriptedMatch.DODGE])
	var rules: RulesEngine = _composition.build_rules_engine(catalog)
	state = _composition.build_phase_rules(catalog).advance_until_question(state, [] as Array[GameEvent])

	# When each question is answered in turn (play, target, react, direction,
	#   pass, pass, no more dodging, strike once)
	var answers: Array[int] = [0, 0, 0, 3, -1, -1, 1, 1]
	var asked: Array = [[PendingChoice.Kind.keys()[state.pending_choice.kind], state.pending_choice.answering_player]]
	for answer: int in answers:
		var question: PendingChoice = state.pending_choice
		var option_index: int = question.options.size() - 1 if answer == -1 else answer
		var result: StepResult = rules.apply_answer(state, Command.new(question.answering_player, question.choice_id, option_index))
		# Then every answer is accepted and leaves a question pending
		assert_eq(result.rejection, StepResult.Rejection.NONE, "Each Main-phase answer should be accepted.")
		assert_not_null(result.state.pending_choice, "Each Main-phase answer should lead to another question.")
		if result.state.pending_choice == null:
			return
		state = result.state
		asked.append([PendingChoice.Kind.keys()[state.pending_choice.kind], state.pending_choice.answering_player])

	# And the questions came in the expected order, ending back with Player 1
	#   on an empty chain
	assert_eq(asked, [
		["PLAY_OR_PASS", 0],
		["CHOOSE_ZONE", 0],
		["PLAY_OR_PASS", 1],
		["CHOOSE_DIRECTION", 1],
		["PLAY_OR_PASS", 0],
		["PLAY_OR_PASS", 1],
		["CHOOSE_YES_OR_NO", 1],
		["CHOOSE_YES_OR_NO", 0],
		["PLAY_OR_PASS", 0],
	], "The Main phase should move from each answer straight to the next question.")
	assert_true(state.chain.is_empty(), "The chain should have resolved and cleared.")
	assert_eq(state.phase, Phase.Kind.MAIN, "The Main phase should continue.")


# --- Helpers ---

func before_each() -> void:
	# Plain-English implementation:
	# 1. Make a fresh inline card catalog.
	# 2. Add two plain Artists, each with their own card.
	# 3. Add both cards, each doing nothing, with 30 copies apiece.
	_catalog = InlineCardCatalog.new()
	_catalog.add_artist(_composition.plain_artist(&"first_artist", &"first_card"))
	_catalog.add_artist(_composition.plain_artist(&"second_artist", &"second_card"))
	var first_card: CardDefinition = _examples.card_with_effect(&"first_card", DoNothingEffect.new())
	first_card.copies = 30
	_catalog.add_card(first_card)
	var second_card: CardDefinition = _examples.card_with_effect(&"second_card", DoNothingEffect.new())
	second_card.copies = 30
	_catalog.add_card(second_card)


## Turn 2 at the start of `phase`, `turn_player` the Turn Player, both Artists on
## their stars, each player holding 2 cards with 10 in the deck.
func _state_at(phase: Phase.Kind, turn_player: int) -> GameState:
	# Plain-English implementation:
	# 1. Start from the two-player example state.
	# 2. Set turn 2, `turn_player` as the Turn Player, and the first step of `phase`.
	# 3. Put Player 1's refreshed Artist (unit 1) at (2, 0) and Player 2's (unit 2) at
	#    (2, 5), and set the next unit id to 3.
	# 4. Give each player 2 cards in hand and 10 in the deck, and return the state.
	var state: GameState = _examples.two_player_state()
	state.turn_number = 2
	state.turn_player = turn_player
	state.phase = phase
	state.phase_step = 0
	state.units[1] = _examples.unit(1, 0, &"first_artist", Unit.Kind.ARTIST, Vector2i(2, 0), false, {})
	state.units[2] = _examples.unit(2, 1, &"second_artist", Unit.Kind.ARTIST, Vector2i(2, 5), false, {})
	state.next_unit_id = 3
	for player: PlayerState in state.players:
		player.hand.assign(_cards(2))
		player.deck.assign(_cards(10))
	return state


func _cards(count: int) -> Array[StringName]:
	# Plain-English implementation:
	# 1. Return a list of `count` copies of the first card.
	var cards: Array[StringName] = []
	for card_number: int in range(count):
		cards.append(&"first_card")
	return cards


func _set_zone(state: GameState, slots: Array) -> void:
	# Plain-English implementation:
	# 1. For each slot from left to right, copy its owner and card position from `slots`
	#    into the state's Masterpiece zone.
	for slot: int in range(MasterpieceZone.SLOT_COUNT):
		state.masterpiece.slot_owner[slot] = slots[slot][0]
		state.masterpiece.slot_card_position[slot] = slots[slot][1]


func _offers_do_nothing(question: PendingChoice) -> bool:
	# Plain-English implementation:
	# 1. Report true as soon as an option's progress is do nothing; otherwise false.
	for option: ChoiceOption in question.options:
		if option.value["progress"] == MasterpieceRules.Progress.DO_NOTHING:
			return true
	return false


## The events of the given kinds, as [kind name, public details].
func _described(events: Array[GameEvent], kinds: Array) -> Array:
	# Plain-English implementation:
	# 1. Keep only the events whose kind is in `kinds`.
	# 2. Turn each into [kind name, public details], in order, and return the list.
	var described: Array = []
	for event: GameEvent in events:
		if kinds.has(event.kind):
			described.append([GameEvent.Kind.keys()[event.kind], event.public_details])
	return described
