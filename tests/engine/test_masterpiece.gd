extends GutTest

## Requirements for the shared Masterpiece zone (step 1.5). Slots are numbered
## 0 to 4, left to right; a player's cards are their mural's positions 0, 1, 2.

const PLAYER_ONE: int = 0
const PLAYER_TWO: int = 1
const EMPTY: int = MasterpieceZone.EMPTY

var _examples: StateExamples = StateExamples.new()
var _composition: EngineTestComposition = EngineTestComposition.new()
var _rules: MasterpieceRules = _composition.build_masterpiece_rules()


## "Progress my Masterpiece", as an Ability effect might say.
class ProgressMyMasterpiece extends CardEffect:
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
		# 1. Progress the controlling player's Masterpiece.
		context.progress_masterpiece(context.controlling_player())


## Fires when its owner Ascends; marks it by placing a "marker" tile in (0, 5).
class MarksAscension extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Fire only on an Artist-ascended event whose player is this passive's owner.
		return event.kind == GameEvent.Kind.ARTIST_ASCENDED and event.public_details["player"] == owner_player

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new effect that places a marker tile.
		return PlaceAMarker.new()


class PlaceAMarker extends CardEffect:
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
		# 1. Place a "marker" tile in zone (0, 5).
		context.place_zone_tile(Vector2i(0, 5), &"marker")


# Requirement: placing puts a supply card into an empty slot, and is required
# when possible, so no "do nothing" is offered (ruling R10).
func test_place_moves_a_card_from_supply_to_an_empty_slot() -> void:
	# Given an empty zone and Player 1's supply [0, 1, 2]
	var state: GameState = _examples.two_player_state()

	# When Player 1 is asked
	var question: PendingChoice = _rules.progress_question(state, PLAYER_ONE)
	# Then every empty slot and supply card is offered, slot by slot, and
	#   nothing else
	assert_eq(question.options.size(), 15, "Five empty slots times three cards should be offered.")
	assert_eq(question.options[0].value, _place(0, 0), "The first option should be card 0 in slot 0.")
	assert_eq(question.options[1].value, _place(0, 1), "Cards should come in order within a slot.")
	assert_eq(question.options[3].value, _place(1, 0), "Slots should come in order.")
	assert_false(_offers_do_nothing(question), "Placing is required, so doing nothing should not be offered.")

	# And when Player 1 places card 1 in slot 3
	var events: Array[GameEvent] = []
	_rules.apply_progress(state, _option(question, _place(3, 1)), PLAYER_ONE, events)

	# Then slot 3 holds Player 1's card 1 and the supply is [0, 2]
	assert_eq(_zone(state), [[EMPTY, EMPTY], [EMPTY, EMPTY], [EMPTY, EMPTY], [PLAYER_ONE, 1], [EMPTY, EMPTY]],
			"Only slot 3 should be filled, with Player 1's card 1.")
	assert_eq(state.players[PLAYER_ONE].masterpiece_supply, [0, 2] as Array[int], "Card 1 should leave the supply.")
	assert_eq(_described(events), [["MASTERPIECE_CARD_PLACED", {"player": PLAYER_ONE, "slot": 3, "card_position": 1}]],
			"The placement should be reported.")


# Requirement: a replaced opponent card goes back to its owner (ruling Q2).
func test_replace_returns_the_opponent_card_to_its_owner() -> void:
	# Given a full zone where slot 0 holds Player 2's card 2, and Player 1 has
	#   card 0 left
	var state: GameState = _examples.two_player_state()
	_set_zone(state, [[PLAYER_TWO, 2], [PLAYER_ONE, 1], [PLAYER_TWO, 0], [PLAYER_TWO, 1], [PLAYER_ONE, 2]])
	state.players[PLAYER_ONE].masterpiece_supply.assign([0])
	state.players[PLAYER_TWO].masterpiece_supply.assign([])
	var question: PendingChoice = _rules.progress_question(state, PLAYER_ONE)
	assert_eq(_values(question), [
		{"progress": MasterpieceRules.Progress.REPLACE, "slot": 0, "card_position": 0},
		{"progress": MasterpieceRules.Progress.REPLACE, "slot": 2, "card_position": 0},
		{"progress": MasterpieceRules.Progress.REPLACE, "slot": 3, "card_position": 0},
		{"progress": MasterpieceRules.Progress.DO_NOTHING},
	], "Each opponent slot should be offered, then doing nothing (replacing is optional).")

	# When Player 1 replaces slot 0 with their card 0
	var events: Array[GameEvent] = []
	_rules.apply_progress(state, question.options[0], PLAYER_ONE, events)

	# Then slot 0 holds Player 1's card 0, and Player 2's supply contains 2
	assert_eq(_zone(state)[0], [PLAYER_ONE, 0], "Slot 0 should hold Player 1's card 0.")
	assert_eq(state.players[PLAYER_TWO].masterpiece_supply, [2] as Array[int], "Player 2's card should go back to Player 2.")
	assert_eq(state.players[PLAYER_ONE].masterpiece_supply, [] as Array[int], "Player 1's card 0 should leave the supply.")
	assert_eq(_described(events), [
		["MASTERPIECE_CARD_RETURNED", {"player": PLAYER_TWO, "slot": 0, "card_position": 2}],
		["MASTERPIECE_CARD_PLACED", {"player": PLAYER_ONE, "slot": 0, "card_position": 0}],
	], "The returned card and the placed card should both be reported.")


# Requirement: swapping exchanges any two slots, including an empty one.
func test_swap_exchanges_two_slots() -> void:
	# Given all of Player 1's cards placed: card 1 in slot 0, card 2 in slot 1,
	#   card 0 in slot 2, and slot 4 empty
	var state: GameState = _examples.two_player_state()
	_set_zone(state, [[PLAYER_ONE, 1], [PLAYER_ONE, 2], [PLAYER_ONE, 0], [PLAYER_TWO, 0], [EMPTY, EMPTY]])
	state.players[PLAYER_ONE].masterpiece_supply.assign([])
	var question: PendingChoice = _rules.progress_question(state, PLAYER_ONE)
	assert_true(_offers_do_nothing(question), "Swapping is optional, so doing nothing should be offered.")
	assert_eq(question.options.size(), 11, "Every pair of slots but two empty ones (all 10 here), then doing nothing.")

	# When slots 1 and 4 are swapped
	var events: Array[GameEvent] = []
	_rules.apply_progress(state, _option(question, {"progress": MasterpieceRules.Progress.SWAP, "slot": 1, "other_slot": 4}), PLAYER_ONE, events)

	# Then slot 1 is empty and slot 4 holds Player 1's card 2
	assert_eq(_zone(state), [[PLAYER_ONE, 1], [EMPTY, EMPTY], [PLAYER_ONE, 0], [PLAYER_TWO, 0], [PLAYER_ONE, 2]],
			"Slots 1 and 4 should have traded contents.")
	assert_false(state.players[PLAYER_ONE].is_ascended, "Cards out of order should not Ascend.")


# Requirement: three of a player's cards adjacent and in order complete the
# Masterpiece: they leave the zone and the Artist Ascends (rulebook).
func test_completed_masterpiece_ascends_and_clears_the_cards() -> void:
	# Given Player 1's cards 0 and 1 in slots 1 and 2, card 2 in supply,
	#   slot 3 empty
	var state: GameState = _examples.two_player_state()
	_set_zone(state, [[PLAYER_TWO, 0], [PLAYER_ONE, 0], [PLAYER_ONE, 1], [EMPTY, EMPTY], [EMPTY, EMPTY]])
	state.players[PLAYER_ONE].masterpiece_supply.assign([2])

	# When Player 1 places card 2 in slot 3
	var events: Array[GameEvent] = []
	_rules.apply_progress(state, _option(_rules.progress_question(state, PLAYER_ONE), _place(3, 2)), PLAYER_ONE, events)

	# Then Player 1 is Ascended, slots 1 to 3 are empty, the supply is [0, 1, 2]
	assert_true(state.players[PLAYER_ONE].is_ascended, "Completing the mural should Ascend Player 1.")
	assert_eq(_zone(state), [[PLAYER_TWO, 0], [EMPTY, EMPTY], [EMPTY, EMPTY], [EMPTY, EMPTY], [EMPTY, EMPTY]],
			"The completed cards should leave the zone; Player 2's card stays.")
	assert_eq(state.players[PLAYER_ONE].masterpiece_supply, [0, 1, 2] as Array[int], "All three cards should be back in the supply.")
	# And an ARTIST_ASCENDED event names Player 1, after the placement
	assert_eq(_described(events), [
		["MASTERPIECE_CARD_PLACED", {"player": PLAYER_ONE, "slot": 3, "card_position": 2}],
		["ARTIST_ASCENDED", {"player": PLAYER_ONE, "completed_slots": [1, 2, 3] as Array[int]}],
	], "The placement and then the Ascension should be reported.")


# Requirement: cards in the wrong order do not complete it.
func test_cards_out_of_order_do_not_complete() -> void:
	# Given Player 1's cards 1, 0, 2 in slots 0, 1, 2
	var state: GameState = _examples.two_player_state()
	_set_zone(state, [[PLAYER_ONE, 1], [PLAYER_ONE, 0], [PLAYER_ONE, 2], [EMPTY, EMPTY], [EMPTY, EMPTY]])
	# Then the Masterpiece is not complete
	assert_false(state.masterpiece.is_complete_for(PLAYER_ONE), "Cards out of order should not complete the mural.")
	# And the same cards in order, further right, are complete
	_set_zone(state, [[EMPTY, EMPTY], [EMPTY, EMPTY], [PLAYER_ONE, 0], [PLAYER_ONE, 1], [PLAYER_ONE, 2]])
	assert_true(state.masterpiece.is_complete_for(PLAYER_ONE), "Cards 0, 1, 2 in adjacent slots should complete the mural.")
	assert_false(state.masterpiece.is_complete_for(PLAYER_TWO), "Player 1's mural should not count for Player 2.")


# Requirement: completing while already Ascended does not Ascend again; the
# cards stay (rulebook).
func test_completing_while_ascended_leaves_cards_in_place() -> void:
	# Given an Ascended Player 1 about to complete their Masterpiece again
	var state: GameState = _examples.two_player_state()
	state.players[PLAYER_ONE].is_ascended = true
	_set_zone(state, [[PLAYER_ONE, 0], [PLAYER_ONE, 1], [EMPTY, EMPTY], [EMPTY, EMPTY], [EMPTY, EMPTY]])
	state.players[PLAYER_ONE].masterpiece_supply.assign([2])

	# When they place the last card
	var events: Array[GameEvent] = []
	_rules.apply_progress(state, _option(_rules.progress_question(state, PLAYER_ONE), _place(2, 2)), PLAYER_ONE, events)

	# Then they are still Ascended once, and the three cards stay in the zone
	assert_true(state.players[PLAYER_ONE].is_ascended, "Player 1 should still be Ascended.")
	assert_eq(_zone(state), [[PLAYER_ONE, 0], [PLAYER_ONE, 1], [PLAYER_ONE, 2], [EMPTY, EMPTY], [EMPTY, EMPTY]],
			"The completed cards should stay while Ascended.")
	assert_eq(_described(events), [["MASTERPIECE_CARD_PLACED", {"player": PLAYER_ONE, "slot": 2, "card_position": 2}]],
			"There should be no second Ascension.")


# Requirement: a Descended player whose completed mural is still in the zone
# Ascends again at their next progress, even choosing "do nothing" (rulebook;
# ruling R21).
func test_do_nothing_still_ascends_a_descended_player_with_a_complete_mural() -> void:
	# Given Player 1, not Ascended, with all three cards complete in slots 0 to 2
	var state: GameState = _examples.two_player_state()
	_set_zone(state, [[PLAYER_ONE, 0], [PLAYER_ONE, 1], [PLAYER_ONE, 2], [EMPTY, EMPTY], [EMPTY, EMPTY]])
	state.players[PLAYER_ONE].masterpiece_supply.assign([])
	var question: PendingChoice = _rules.progress_question(state, PLAYER_ONE)

	# When they choose to do nothing
	var events: Array[GameEvent] = []
	_rules.apply_progress(state, _option(question, {"progress": MasterpieceRules.Progress.DO_NOTHING}), PLAYER_ONE, events)

	# Then they Ascend and the cards leave the zone
	assert_true(state.players[PLAYER_ONE].is_ascended, "The completed mural should Ascend Player 1 again.")
	assert_eq(state.players[PLAYER_ONE].masterpiece_supply, [0, 1, 2] as Array[int], "The cards should return to the supply.")
	assert_eq(_described(events), [["ARTIST_ASCENDED", {"player": PLAYER_ONE, "completed_slots": [0, 1, 2] as Array[int]}]], "Only the Ascension should be reported.")


# Requirement: a Descended opponent whose completed mural is still in the zone
# Ascends at the next progress step, even someone else's (ruling R21, open).
func test_opponent_with_a_complete_mural_ascends_at_your_progress() -> void:
	# Given Player 2, not Ascended, with a complete mural in slots 0 to 2, and
	#   Player 1 with all three cards in supply
	var state: GameState = _examples.two_player_state()
	_set_zone(state, [[PLAYER_TWO, 0], [PLAYER_TWO, 1], [PLAYER_TWO, 2], [EMPTY, EMPTY], [EMPTY, EMPTY]])
	state.players[PLAYER_TWO].masterpiece_supply.assign([])

	# When Player 1 places card 0 in slot 3
	var events: Array[GameEvent] = []
	_rules.apply_progress(state, _option(_rules.progress_question(state, PLAYER_ONE), _place(3, 0)), PLAYER_ONE, events)

	# Then Player 2 Ascends, after Player 1's placement, and Player 1 does not
	assert_true(state.players[PLAYER_TWO].is_ascended, "Player 2's complete mural should Ascend Player 2.")
	assert_false(state.players[PLAYER_ONE].is_ascended, "Player 1's mural isn't complete.")
	assert_eq(_described(events), [
		["MASTERPIECE_CARD_PLACED", {"player": PLAYER_ONE, "slot": 3, "card_position": 0}],
		["ARTIST_ASCENDED", {"player": PLAYER_TWO, "completed_slots": [0, 1, 2] as Array[int]}],
	], "Player 1's placement and then Player 2's Ascension should be reported.")


# Requirement: a card effect can progress the Masterpiece; the question goes
# through the same recorded answers as any other, and Ascending fires passives.
func test_card_effect_progress_asks_then_ascends_and_fires_passives() -> void:
	# Given Player 1's cards 0 and 1 in slots 1 and 2, card 2 in supply, and a
	#   Player 1 passive that marks their Ascension
	var catalog: InlineCardCatalog = InlineCardCatalog.new()
	catalog.add_artist(_composition.plain_artist(&"first_artist", &"first_card"))
	catalog.add_artist(_composition.plain_artist(&"second_artist", &"second_card"))
	catalog.artist(&"first_artist").passive_triggers.assign([MarksAscension.new()])
	catalog.add_card(_examples.card_with_effect(&"progress", ProgressMyMasterpiece.new()))
	var runner: EffectRunner = _composition.build_effect_runner(catalog)
	var state: GameState = _examples.two_player_state()
	_set_zone(state, [[EMPTY, EMPTY], [PLAYER_ONE, 0], [PLAYER_ONE, 1], [EMPTY, EMPTY], [EMPTY, EMPTY]])
	state.players[PLAYER_ONE].masterpiece_supply.assign([2])

	# When the effect resolves
	var asked: ResolutionOutcome = runner.run(_examples.card_effect_record(state, &"progress", PLAYER_ONE))

	# Then it stops on Player 1's PROGRESS_MASTERPIECE question, required (no "do nothing")
	assert_eq(asked.raised_choice.kind, PendingChoice.Kind.PROGRESS_MASTERPIECE, "The effect should ask the progress question.")
	assert_eq(asked.raised_choice.answering_player, PLAYER_ONE, "Player 1 should answer.")
	assert_eq(_values(asked.raised_choice), [_place(0, 2), _place(3, 2), _place(4, 2)],
			"Each empty slot should be offered for card 2, and nothing else.")

	# And when Player 1 places card 2 in slot 3, they Ascend and the passive fires
	var finished: ResolutionOutcome = runner.run(_examples.with_answer(asked.resulting_state.open_resolution, 1))
	assert_true(finished.resulting_state.players[PLAYER_ONE].is_ascended, "Completing the mural should Ascend Player 1.")
	assert_eq(_described(finished.new_events), [
		["MASTERPIECE_CARD_PLACED", {"player": PLAYER_ONE, "slot": 3, "card_position": 2}],
		["ARTIST_ASCENDED", {"player": PLAYER_ONE, "completed_slots": [1, 2, 3] as Array[int]}],
		["ZONE_TILE_PLACED", {"zone": Vector2i(0, 5), "tile": &"marker"}],
	], "The placement, the Ascension and then the passive should happen in order.")


# --- Helpers ---

func _place(slot: int, card_position: int) -> Dictionary:
	# Plain-English implementation:
	# 1. Return the answer value that places card position `card_position` in `slot`.
	return {"progress": MasterpieceRules.Progress.PLACE, "slot": slot, "card_position": card_position}


func _option(question: PendingChoice, value: Dictionary) -> ChoiceOption:
	# Plain-English implementation:
	# 1. Return the first option of `question` whose value equals `value`.
	# 2. If none does, fail the test and return null.
	for option: ChoiceOption in question.options:
		if option.value == value:
			return option
	fail_test("%s should be offered." % value)
	return null


func _offers_do_nothing(question: PendingChoice) -> bool:
	# Plain-English implementation:
	# 1. Report whether any option's value is the do-nothing progress.
	return _values(question).has({"progress": MasterpieceRules.Progress.DO_NOTHING})


func _values(question: PendingChoice) -> Array:
	# Plain-English implementation:
	# 1. Collect each option's value, in order, and return the list.
	var values: Array = []
	for option: ChoiceOption in question.options:
		values.append(option.value)
	return values


## Each slot as [owner, card position], left to right.
func _zone(state: GameState) -> Array:
	# Plain-English implementation:
	# 1. For each slot from left to right, record [owner, card position].
	# 2. Return the list.
	var slots: Array = []
	for slot: int in range(MasterpieceZone.SLOT_COUNT):
		slots.append([state.masterpiece.slot_owner[slot], state.masterpiece.slot_card_position[slot]])
	return slots


func _set_zone(state: GameState, slots: Array) -> void:
	# Plain-English implementation:
	# 1. For each slot from left to right, copy its owner and card position from `slots`
	#    into the state's Masterpiece zone.
	for slot: int in range(MasterpieceZone.SLOT_COUNT):
		state.masterpiece.slot_owner[slot] = slots[slot][0]
		state.masterpiece.slot_card_position[slot] = slots[slot][1]


func _described(events: Array[GameEvent]) -> Array:
	# Plain-English implementation:
	# 1. Turn each event into [kind name, public details], in order, and return the list.
	var described: Array = []
	for event: GameEvent in events:
		described.append([GameEvent.Kind.keys()[event.kind], event.public_details])
	return described
