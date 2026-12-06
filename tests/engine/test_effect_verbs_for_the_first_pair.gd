extends GutTest

## Requirements for the engine abilities the Calligrapher and the Dancer need
## (step 2.2). Engine tests: effects are built inline, no card data (V15).

const PLAYER_ONE: int = 0
const PLAYER_TWO: int = 1

var _examples: StateExamples = StateExamples.new()
var _composition: EngineTestComposition = EngineTestComposition.new()


## Fires when unit 1 moves; its behaviour leaves a "trail" tile where unit 1
## came from, read from the event that fired it.
class TrailsUnitOne extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, _owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Fire on a UNIT_MOVED event for unit 1.
		return event.kind == GameEvent.Kind.UNIT_MOVED and event.public_details["unit_id"] == 1

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new behaviour that leaves a trail where the unit came from.
		return LeaveATrailWhereItCameFrom.new()


class LeaveATrailWhereItCameFrom extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing: this effect has no cost.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Read the event that fired this passive.
		# 2. Place a "trail" tile in the zone it names as "from".
		context.place_zone_tile(context.triggering_event().public_details["from"], &"trail")


## Fires when a turn starts; its behaviour asks its owner a yes-or-no question,
## then marks the zone (turn number, 1) read from the event that fired it.
class MarksTheTurnNumberAfterAsking extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, _owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Fire on every turn-started event.
		return event.kind == GameEvent.Kind.TURN_STARTED

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new behaviour that asks, then marks the turn number.
		return AskThenMarkTheTurnNumber.new()


class AskThenMarkTheTurnNumber extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing: this effect has no cost.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Ask the controlling player a yes-or-no question (the run stops here
		#    the first time, and re-runs once it is answered).
		# 2. Place a "turn" tile in the zone (turn number of the triggering event, 1).
		context.choose_yes_or_no(context.controlling_player(), "Mark the turn?")
		var turn_number: int = context.triggering_event().public_details["turn_number"]
		context.place_zone_tile(Vector2i(turn_number, 1), &"turn")


## Fires when any unit enters (1, 2) or (2, 2); its behaviour places a
## "watched" tile in (0, 5).
class WatchesTwoZones extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, _owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Walk every zone the event says a unit entered.
		# 2. Report true as soon as one is (1, 2) or (2, 2); otherwise report false.
		for entered_zone: Vector2i in event.entered_zones().values():
			if entered_zone == Vector2i(1, 2) or entered_zone == Vector2i(2, 2):
				return true
		return false

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new behaviour that places a "watched" tile.
		return PlaceAWatchedTile.new()


class PlaceAWatchedTile extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing: this effect has no cost.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Place a "watched" tile in (0, 5).
		context.place_zone_tile(Vector2i(0, 5), &"watched")


## Fires when unit 1 moves; its behaviour places an "unit_two_here" tile in the
## zone unit 2 stands in at that moment.
class MarksWhereUnitTwoIs extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, _owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Fire on a UNIT_MOVED event for unit 1.
		return event.kind == GameEvent.Kind.UNIT_MOVED and event.public_details["unit_id"] == 1

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new behaviour that marks where unit 2 is.
		return MarkWhereUnitTwoIs.new()


class MarkWhereUnitTwoIs extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing: this effect has no cost.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Place an "unit_two_here" tile in unit 2's current zone.
		context.place_zone_tile(context.unit(2).zone, &"unit_two_here")


## Fires when any card is drawn; its behaviour places a tile, named after the
## drawn card if it can see it or "nothing_seen" if not, in its owner's corner:
## (0, 0) for Player 1, (4, 5) for Player 2.
class ReportsWhatWasDrawn extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, _owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Fire on every card-drawn event.
		return event.kind == GameEvent.Kind.CARD_DRAWN

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new behaviour that reports what it saw.
		return ReportWhatWasDrawn.new()


class ReportWhatWasDrawn extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing: this effect has no cost.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Read the triggering event's private card id, or "nothing_seen".
		# 2. Place a tile with that name in the controlling player's corner.
		var seen: StringName = context.triggering_event().private_details.get("card_id", &"nothing_seen")
		var corner: Vector2i = Vector2i(0, 0) if context.controlling_player() == 0 else Vector2i(4, 5)
		context.place_zone_tile(corner, seen)


# Requirement: a passive's behaviour can read the event that fired it, so it can
# act on the zones a unit left or passed (the Dancer's Scale trail).
func test_a_passive_reads_the_event_that_fired_it() -> void:
	# Given a passive that fires when unit 1 moves and places a "trail" tile in
	#   the zone named "from" in the event that fired it
	var catalog: InlineCardCatalog = _plain_catalog()
	catalog.artist(&"first_artist").passive_triggers.assign([TrailsUnitOne.new()])
	var state: GameState = _examples.two_player_state()
	_examples.place_unit(state, PLAYER_ONE, &"brush", Vector2i(1, 1))
	var context: EffectRunContext = _context_over(state, catalog)

	# When unit 1 moves from (1, 1) to (1, 2)
	context.move_unit(1, Direction.Kind.TOWARD_PLAYER_TWO, 1)

	# Then a "trail" tile is in (1, 1)
	assert_eq(context.board().zone_tiles.get(Vector2i(1, 1)), &"trail", "The passive should leave its trail where the unit came from.")
	# And outside a trigger (an effect on the chain) the triggering event is null
	assert_null(context.triggering_event(), "An effect on the chain was fired by no event.")


# Requirement: a passive reads the private part of the event that fired it only
# when its owner may see it, so an opponent's passive can't learn a drawn card.
func test_a_passive_sees_a_private_detail_only_when_its_owner_may() -> void:
	# Given both Artists have a passive that fires on any draw and reports the
	#   drawn card if it can see it
	var catalog: InlineCardCatalog = _plain_catalog()
	catalog.artist(&"first_artist").passive_triggers.assign([ReportsWhatWasDrawn.new()])
	catalog.artist(&"second_artist").passive_triggers.assign([ReportsWhatWasDrawn.new()])
	# And Player 2's deck holds "second_card"
	var state: GameState = _examples.two_player_state()
	state.players[PLAYER_TWO].deck.assign([&"second_card"])
	var context: EffectRunContext = _context_over(state, catalog)

	# When Player 2 draws it
	context.draw_cards(PLAYER_TWO, 1)

	# Then Player 2's passive saw the card, and Player 1's saw nothing
	assert_eq(context.board().zone_tiles.get(Vector2i(4, 5)), &"second_card", "The drawing player's passive should see the card.")
	assert_eq(context.board().zone_tiles.get(Vector2i(0, 0)), &"nothing_seen", "The opponent's passive should not see the card.")


# Requirement: a passive the phase rules queue reads the event that fired it
# too, and still reads it when its resolution re-runs after an answer.
func test_a_queued_passive_reads_its_event_across_an_answer() -> void:
	# Given a passive that fires when a turn starts, asks its owner a yes-or-no
	#   question, then places a "turn" tile at (turn number, 1) read from the
	#   event that fired it
	var catalog: InlineCardCatalog = _plain_catalog()
	catalog.artist(&"first_artist").passive_triggers.assign([MarksTheTurnNumberAfterAsking.new()])
	# And turn 2 is about to start, Player 1 the Turn Player
	var state: GameState = _turn_about_to_start(2)

	# When the rules advance to its question
	var events: Array[GameEvent] = []
	state = _composition.build_phase_rules(catalog).advance_until_question(state, events)

	# Then the open resolution holds the TURN_STARTED event that fired it
	assert_eq(state.pending_choice.kind, PendingChoice.Kind.CHOOSE_YES_OR_NO, "The passive should be asking its question.")
	assert_eq(state.open_resolution.triggering_event.kind, GameEvent.Kind.TURN_STARTED, "The paused passive should keep the event that fired it.")
	# And when Player 1 answers
	var answered: StepResult = _composition.build_rules_engine(catalog).apply_answer(state, Command.new(PLAYER_ONE, state.pending_choice.choice_id, 0))
	# Then the re-run read the same event: a "turn" tile is at (2, 1)
	assert_eq(answered.rejection, StepResult.Rejection.NONE, "The answer should be accepted.")
	assert_eq(answered.state.board.zone_tiles.get(Vector2i(2, 1)), &"turn", "The re-run should read turn 2 from the event that fired it.")


# Requirement: units moved together shift as one (Flowing Ink, ruling R31).
func test_units_moved_together_shift_as_one() -> void:
	# Given units 1 at (1, 1) and 2 at (1, 2), both in the list, moving
	#   TOWARD_PLAYER_TWO
	# And a passive that, when unit 1 moves, marks where unit 2 stands
	var catalog: InlineCardCatalog = _plain_catalog()
	catalog.artist(&"first_artist").passive_triggers.assign([MarksWhereUnitTwoIs.new()])
	var state: GameState = _examples.two_player_state()
	_examples.place_unit(state, PLAYER_ONE, &"brush", Vector2i(1, 1))
	_examples.place_unit(state, PLAYER_TWO, &"brush", Vector2i(1, 2))
	var context: EffectRunContext = _context_over(state, catalog)

	# When they move together
	var moved: Array[int] = context.move_units_together([1, 2] as Array[int], Direction.Kind.TOWARD_PLAYER_TWO)

	# Then unit 2 is at (1, 3) and unit 1 at (1, 2): unit 1 follows into the
	#   zone unit 2 left, and the passive runs only after both have moved
	assert_eq(moved, [1, 2] as Array[int], "Both units should move.")
	assert_eq(context.unit(1).zone, Vector2i(1, 2), "Unit 1 should follow into the zone unit 2 left.")
	assert_eq(context.unit(2).zone, Vector2i(1, 3), "Unit 2 should move one zone.")
	assert_eq(_described(context.produced_events()), [
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(1, 1), "to": Vector2i(1, 2), "skipped_zones": [], "moved_together": 1}],
		["UNIT_MOVED", {"unit_id": 2, "from": Vector2i(1, 2), "to": Vector2i(1, 3), "skipped_zones": [], "moved_together": 1}],
		["ZONE_TILE_PLACED", {"zone": Vector2i(1, 3), "tile": &"unit_two_here"}],
	], "Each unit should report one move, in unit-id order, before any trigger runs.")

	# And given instead a unit not in the list at (1, 3)
	var blocked: GameState = _examples.two_player_state()
	_examples.place_unit(blocked, PLAYER_ONE, &"brush", Vector2i(1, 1))
	_examples.place_unit(blocked, PLAYER_TWO, &"brush", Vector2i(1, 2))
	_examples.place_unit(blocked, PLAYER_TWO, &"brush", Vector2i(1, 3))
	var blocked_context: EffectRunContext = _context_over(blocked, _plain_catalog())
	var blocked_moved: Array[int] = blocked_context.move_units_together([1, 2] as Array[int], Direction.Kind.TOWARD_PLAYER_TWO)
	# Then neither moves (unit 2 is blocked, and unit 1 is behind it), each with
	#   a UNIT_MOVE_FAILED event
	assert_eq(blocked_moved, [] as Array[int], "Neither unit should move.")
	assert_eq(blocked_context.unit(1).zone, Vector2i(1, 1), "Unit 1 should stay behind the blocked unit.")
	assert_eq(blocked_context.unit(2).zone, Vector2i(1, 2), "Unit 2 should stay in front of the blocker.")
	assert_eq(_described(blocked_context.produced_events()), [
		["UNIT_MOVE_FAILED", {"unit_id": 1, "from": Vector2i(1, 1), "direction": Direction.Kind.TOWARD_PLAYER_TWO, "moved_together": 1}],
		["UNIT_MOVE_FAILED", {"unit_id": 2, "from": Vector2i(1, 2), "direction": Direction.Kind.TOWARD_PLAYER_TWO, "moved_together": 1}],
	], "Each unit that couldn't move should report it.")


# Requirement: moving together settles each line on its own, fails a whole line
# that meets the board edge, ignores repeated ids and ids not on the board, and
# does nothing once the run has stopped (ruling R31).
func test_units_moved_together_handle_edges_and_separate_lines() -> void:
	# Given a line of three units against the far edge: (0, 3), (0, 4), (0, 5)
	var edge: GameState = _examples.two_player_state()
	for row: int in [3, 4, 5]:
		_examples.place_unit(edge, PLAYER_ONE, &"brush", Vector2i(0, row))
	var edge_context: EffectRunContext = _context_over(edge, _plain_catalog())
	# When they move together TOWARD_PLAYER_TWO
	# Then none moves: the front one is at the edge and the others are behind it
	assert_eq(edge_context.move_units_together([1, 2, 3] as Array[int], Direction.Kind.TOWARD_PLAYER_TWO), [] as Array[int], "A line against the edge should not move.")
	assert_eq(edge_context.produced_events().size(), 3, "Each unit in the line should report its failed move.")

	# And given units 1 at (0, 0) and 2 at (0, 1), blocked by unit 3 (not moving)
	#   at (0, 2), and a free unit 4 at (3, 3)
	var lines: GameState = _examples.two_player_state()
	_examples.place_unit(lines, PLAYER_ONE, &"brush", Vector2i(0, 0))
	_examples.place_unit(lines, PLAYER_ONE, &"brush", Vector2i(0, 1))
	_examples.place_unit(lines, PLAYER_TWO, &"brush", Vector2i(0, 2))
	_examples.place_unit(lines, PLAYER_ONE, &"brush", Vector2i(3, 3))
	var lines_context: EffectRunContext = _context_over(lines, _plain_catalog())
	# When [4, 2, 1, 2, 99] move together (2 repeated, 99 not on the board)
	var moved: Array[int] = lines_context.move_units_together([4, 2, 1, 2, 99] as Array[int], Direction.Kind.TOWARD_PLAYER_TWO)
	# Then only unit 4 moves, and each unit is reported once, in unit-id order
	assert_eq(moved, [4] as Array[int], "Only the free line should move.")
	assert_eq(lines_context.unit(4).zone, Vector2i(3, 4), "The free unit should move one zone.")
	assert_eq(_described(lines_context.produced_events()), [
		["UNIT_MOVE_FAILED", {"unit_id": 1, "from": Vector2i(0, 0), "direction": Direction.Kind.TOWARD_PLAYER_TWO, "moved_together": 1}],
		["UNIT_MOVE_FAILED", {"unit_id": 2, "from": Vector2i(0, 1), "direction": Direction.Kind.TOWARD_PLAYER_TWO, "moved_together": 1}],
		["UNIT_MOVED", {"unit_id": 4, "from": Vector2i(3, 3), "to": Vector2i(3, 4), "skipped_zones": [], "moved_together": 1}],
	], "Repeated ids and ids not on the board should be ignored.")

	# And once the run has stopped on a question, moving together does nothing
	lines_context.choose_yes_or_no(PLAYER_ONE, "Stop here?")
	assert_eq(lines_context.move_units_together([4] as Array[int], Direction.Kind.TOWARD_PLAYER_TWO), [] as Array[int], "A stopped run should move nothing.")
	assert_eq(lines_context.unit(4).zone, Vector2i(3, 4), "A stopped run should leave units where they are.")


# Requirement: a teleport through a row or column isn't blocked, enters only the
# destination, and reports the zones it passed (Diving Step, ruling R24).
func test_teleport_through_reports_passed_zones_and_enters_only_the_destination() -> void:
	# Given unit 1 at (0, 2), unit 2 at (2, 2), and a passive watching units
	#   entering (1, 2) or (2, 2)
	var catalog: InlineCardCatalog = _plain_catalog()
	catalog.artist(&"second_artist").passive_triggers.assign([WatchesTwoZones.new()])
	var state: GameState = _examples.two_player_state()
	_examples.place_unit(state, PLAYER_ONE, &"brush", Vector2i(0, 2))
	_examples.place_unit(state, PLAYER_TWO, &"brush", Vector2i(2, 2))
	var context: EffectRunContext = _context_over(state, catalog)

	# When unit 1 teleports through to (4, 2)
	var teleported: bool = context.teleport_unit_through(1, Vector2i(4, 2))

	# Then it is at (4, 2), the UNIT_MOVED event lists (1, 2), (2, 2) and (3, 2)
	#   as passed, and the passive didn't fire
	assert_true(teleported, "The teleport should succeed past the unit in the way.")
	assert_eq(context.unit(1).zone, Vector2i(4, 2), "The unit should arrive at the destination.")
	assert_eq(_described(context.produced_events()), [
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(0, 2), "to": Vector2i(4, 2), "skipped_zones": [Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2)], "teleported": true}],
	], "The teleport should report every zone it passed, and nothing else.")
	assert_false(context.board().zone_tiles.has(Vector2i(0, 5)), "Passing a watched zone should not count as entering it.")

	# And a teleport to an occupied zone, or one off its row and column, fails
	assert_false(context.teleport_unit_through(1, Vector2i(2, 2)), "A teleport into an occupied zone should fail.")
	assert_false(context.teleport_unit_through(1, Vector2i(3, 3)), "A teleport off the unit's row and column should fail.")
	assert_false(context.teleport_unit_through(1, Vector2i(5, 2)), "A teleport off the board should fail.")
	assert_eq(context.unit(1).zone, Vector2i(4, 2), "Failed teleports should leave the unit where it was.")
	assert_eq(context.produced_events().size(), 1, "Failed teleports should record nothing.")

	# And a teleport whose destination is a watched zone does fire the passive
	var arriving: GameState = _examples.two_player_state()
	_examples.place_unit(arriving, PLAYER_ONE, &"brush", Vector2i(0, 2))
	var arriving_context: EffectRunContext = _context_over(arriving, catalog)
	assert_true(arriving_context.teleport_unit_through(1, Vector2i(2, 2)), "The teleport should succeed.")
	assert_eq(arriving_context.board().zone_tiles.get(Vector2i(0, 5)), &"watched", "Arriving in a watched zone counts as entering it.")


# Requirement: a direction question can offer only some directions, still in
# Direction order.
func test_a_direction_question_can_offer_only_some_directions() -> void:
	# Given an effect asking for a direction among [RIGHT, TOWARD_PLAYER_TWO, LEFT]
	var context: EffectRunContext = _context_over(_examples.two_player_state(), _plain_catalog())
	var some_directions: Array[Direction.Kind] = [Direction.Kind.RIGHT, Direction.Kind.TOWARD_PLAYER_TWO, Direction.Kind.LEFT]

	# When it runs
	context.choose_direction_among(PLAYER_ONE, some_directions, "Which way?")

	# Then the question offers TOWARD_PLAYER_TWO, LEFT, RIGHT, in that order,
	#   and not TOWARD_PLAYER_ONE
	var question: PendingChoice = context.stopped_on_choice()
	assert_eq(question.kind, PendingChoice.Kind.CHOOSE_DIRECTION, "It should be a direction question.")
	var offered: Array = question.options.map(func(option: ChoiceOption) -> Direction.Kind: return option.value["direction"])
	assert_eq(offered, [Direction.Kind.TOWARD_PLAYER_TWO, Direction.Kind.LEFT, Direction.Kind.RIGHT],
			"Only the given directions should be offered, in Direction order.")
	# And when the same question is re-run answered with option 1, it returns LEFT
	var answered: EffectRunContext = _context_over(_examples.two_player_state(), _plain_catalog(), [1] as Array[int], context.asked_choice_fingerprints())
	assert_eq(answered.choose_direction_among(PLAYER_ONE, some_directions, "Which way?"), Direction.Kind.LEFT, "Option 1 should be LEFT.")


# Requirement: an effect can ask its player to choose a card from their hand,
# and only that player sees which cards are offered.
func test_an_effect_can_ask_for_a_card_from_its_own_hand() -> void:
	# Given Player 1 holding [&"first_card_a", &"first_card_b"], and an effect
	#   that reads Player 1's hand and asks Player 1 to choose one
	var catalog: InlineCardCatalog = _plain_catalog()
	catalog.add_card(_examples.card_with_effect(&"first_card_a", DoNothingEffect.new()))
	catalog.add_card(_examples.card_with_effect(&"first_card_b", DoNothingEffect.new()))
	var state: GameState = _examples.two_player_state()
	state.players[PLAYER_ONE].hand.assign([&"first_card_a", &"first_card_b"])
	var context: EffectRunContext = _context_over(state, catalog)

	# When it runs
	var hand: Array[StringName] = context.hand(PLAYER_ONE)
	context.choose_card(PLAYER_ONE, hand, "Which card?")

	# Then a CHOOSE_CARD question offers both cards in hand order to Player 1
	var question: PendingChoice = context.stopped_on_choice()
	assert_eq(hand, [&"first_card_a", &"first_card_b"] as Array[StringName], "The hand should be read in hand order.")
	assert_eq(question.kind, PendingChoice.Kind.CHOOSE_CARD, "It should be a card question.")
	assert_eq(question.answering_player, PLAYER_ONE, "Player 1 should answer it.")
	var offered: Array = question.options.map(func(option: ChoiceOption) -> StringName: return option.value["card_id"])
	assert_eq(offered, [&"first_card_a", &"first_card_b"], "Both cards should be offered, in hand order.")
	# And Player 2's view of the question shows its kind, but neither the cards
	#   nor how many
	state.pending_choice = question
	var seen_by_player_two: Dictionary = state.view_for(PLAYER_TWO).visible_state["pending_choice"]
	assert_eq(seen_by_player_two["kind"], PendingChoice.Kind.CHOOSE_CARD, "Player 2 should see what kind of question it is.")
	assert_false(seen_by_player_two.has("option_count"), "Player 2 should not see how many cards are offered.")
	assert_false(seen_by_player_two.has("options"), "Player 2 should not see which cards are offered.")
	# And when the same question is re-run answered with option 1, it returns
	#   the second card
	var answered: EffectRunContext = _context_over(state, catalog, [1] as Array[int], context.asked_choice_fingerprints())
	assert_eq(answered.choose_card(PLAYER_ONE, hand, "Which card?"), &"first_card_b", "Option 1 should be the second card.")


# Requirement: an Ascended Artist can Descend, and only an Ascended one.
func test_descend_turns_the_artist_back_and_fails_when_not_ascended() -> void:
	# Given Player 1 Ascended
	var state: GameState = _examples.two_player_state()
	state.players[PLAYER_ONE].is_ascended = true
	var context: EffectRunContext = _context_over(state, _plain_catalog())

	# When an effect Descends Player 1
	var descended: bool = context.descend(PLAYER_ONE)

	# Then Player 1 is no longer Ascended, with an ARTIST_DESCENDED event
	assert_true(descended, "An Ascended Artist should Descend.")
	assert_false(state.players[PLAYER_ONE].is_ascended, "Player 1 should no longer be Ascended.")
	assert_eq(_described(context.produced_events()), [["ARTIST_DESCENDED", {"player": PLAYER_ONE}]], "Descending should be reported.")
	# And Descending Player 2, who isn't Ascended, fails and records nothing
	assert_false(context.descend(PLAYER_TWO), "An Artist who isn't Ascended can't Descend.")
	assert_eq(context.produced_events().size(), 1, "A failed Descend should record nothing.")
	# And once the run has stopped on a question, Descending does nothing
	state.players[PLAYER_TWO].is_ascended = true
	context.choose_yes_or_no(PLAYER_ONE, "Stop here?")
	assert_false(context.descend(PLAYER_TWO), "A stopped run should not Descend anyone.")
	assert_true(state.players[PLAYER_TWO].is_ascended, "Player 2 should still be Ascended.")


# Requirement: an effect can find its player's Artist, read how many of a token
# are left in the pool, and summon the first of several summon definitions that
# is still available (ruling R29: the first free colour).
func test_artist_unit_tokens_left_and_the_first_available_summon() -> void:
	# Given Player 1's Artist (unit 1) on the board, Player 2's Artist off it,
	#   Player 1 owning 5 "mark" tokens with 2 on unit 1 and 1 in zone (4, 4), and
	#   one each of the summons "first_artist.red" and "first_artist.blue", red
	#   already summoned
	var catalog: InlineCardCatalog = _plain_catalog()
	var artist: ArtistDefinition = catalog.artist(&"first_artist")
	artist.token_pool[&"mark"] = 5
	artist.summon_pool[&"first_artist.red"] = 1
	artist.summon_pool[&"first_artist.blue"] = 1
	var state: GameState = _examples.two_player_state()
	state.units[1] = _examples.unit(1, PLAYER_ONE, &"first_artist", Unit.Kind.ARTIST, Vector2i(2, 0), false, {&"mark": 2})
	state.units[2] = _examples.unit(2, PLAYER_ONE, &"first_artist.red", Unit.Kind.SUMMON, Vector2i(0, 0), false, {})
	state.next_unit_id = 3
	state.board.zone_tokens[Vector2i(4, 4)] = {&"mark": 1} as Dictionary[StringName, int]
	var context: EffectRunContext = _context_over(state, catalog)
	var colours: Array[StringName] = [&"first_artist.red", &"first_artist.blue"]

	# When the effect reads and summons
	# Then Player 1's Artist is unit 1, and Player 2's is not on the board
	assert_eq(context.artist_unit_id(PLAYER_ONE), 1, "Player 1's Artist should be unit 1.")
	assert_eq(context.artist_unit_id(PLAYER_TWO), EffectContext.NO_ARTIST_ON_BOARD, "Player 2's Artist is not on the board.")
	# And 2 "mark" tokens are left in the pool, tokens in zones counting as used
	assert_eq(context.tokens_left_in_pool(&"mark"), 2, "5 owned minus 2 on a unit and 1 in a zone should leave 2.")
	assert_eq(context.summons_left(PLAYER_ONE, &"first_artist.red"), 0, "Red is on the board.")
	assert_eq(context.summons_left(PLAYER_ONE, &"first_artist.blue"), 1, "Blue is still in the pool.")
	# And summoning into an occupied zone fails, keeping blue in the pool
	assert_eq(context.summon_first_available(PLAYER_ONE, colours, Vector2i(2, 0)), EffectContext.SUMMON_FAILED, "An occupied zone makes the summon fail.")
	# And the first available summon is blue, red being on the board already
	var summoned: int = context.summon_first_available(PLAYER_ONE, colours, Vector2i(1, 1))
	assert_eq(context.unit(summoned).definition_id, &"first_artist.blue", "The first colour still free should be summoned.")
	# But with both on the board, nothing more is summoned
	assert_eq(context.summon_first_available(PLAYER_ONE, colours, Vector2i(3, 3)), EffectContext.SUMMON_FAILED, "No colour is left to summon.")
	assert_eq(context.unit_in_zone(Vector2i(3, 3)), -1, "Nothing should stand in (3, 3).")
	# And once the run has stopped on a question, nothing is summoned either
	var stopped: EffectRunContext = _context_over(_examples.two_player_state(), catalog)
	stopped.choose_yes_or_no(PLAYER_ONE, "Stop here?")
	assert_eq(stopped.summon_first_available(PLAYER_ONE, colours, Vector2i(1, 1)), EffectContext.SUMMON_FAILED, "A stopped run should summon nothing.")


# --- Helpers ---

func _plain_catalog() -> InlineCardCatalog:
	# Plain-English implementation:
	# 1. Create an empty inline catalog.
	# 2. Add the two plain Artists and their cards (each doing nothing, 30 copies),
	#    and return the catalog.
	var catalog: InlineCardCatalog = InlineCardCatalog.new()
	catalog.add_artist(_composition.plain_artist(&"first_artist", &"first_card"))
	catalog.add_artist(_composition.plain_artist(&"second_artist", &"second_card"))
	for card_id: StringName in [&"first_card", &"second_card"]:
		var card: CardDefinition = _examples.card_with_effect(card_id, DoNothingEffect.new())
		card.copies = 30
		catalog.add_card(card)
	return catalog


## A context over a working copy of `state`, as the runner would create it for
## Player 1's effect on chain slot 1, with the given recorded answers and the
## fingerprints of the questions they answer (none by default), as a re-run gets
## them.
func _context_over(state: GameState, catalog: CardCatalog, answers: Array[int] = [], asked_choice_fingerprints: Array[String] = []) -> EffectRunContext:
	# Plain-English implementation:
	# 1. Build a record of Player 1's tested card effect over `state`, holding the
	#    fingerprints of the questions already asked.
	# 2. Create an effect context from that record, `state` itself as the working
	#    state (so a test can check what the effect changed), and the answers,
	#    and return it.
	var record: ResolutionRecord = _examples.card_effect_record(state, &"tested_card", PLAYER_ONE)
	record.asked_choice_fingerprints.assign(asked_choice_fingerprints)
	return _composition.build_effect_context_factory(catalog).create_context(record, state, answers.duplicate())


## Turn `turn_number` about to start, Player 1 the Turn Player, both Artists on
## the board, each player with 2 cards in hand and 10 in the deck.
func _turn_about_to_start(turn_number: int) -> GameState:
	# Plain-English implementation:
	# 1. Start from the two-player example state at the start of the turn, Player 1
	#    the Turn Player.
	# 2. Put Player 1's Artist (unit 1) at (2, 0) and Player 2's (unit 2) at (2, 5).
	# 3. Give each player 2 cards in hand and 10 in the deck, and return the state.
	var state: GameState = _examples.two_player_state()
	state.turn_number = turn_number
	state.turn_player = PLAYER_ONE
	state.phase = Phase.Kind.START_OF_TURN
	state.phase_step = 0
	state.units[1] = _examples.unit(1, PLAYER_ONE, &"first_artist", Unit.Kind.ARTIST, Vector2i(2, 0), false, {})
	state.units[2] = _examples.unit(2, PLAYER_TWO, &"second_artist", Unit.Kind.ARTIST, Vector2i(2, 5), false, {})
	state.next_unit_id = 3
	for player: PlayerState in state.players:
		var cards: Array[StringName] = []
		for card_number: int in range(12):
			cards.append(&"first_card")
		player.hand.assign(cards.slice(0, 2))
		player.deck.assign(cards.slice(2))
	return state


## Each event as [kind name, public details], for literal comparison.
func _described(events: Array[GameEvent]) -> Array:
	# Plain-English implementation:
	# 1. Turn each event into a pair of its kind name and its public details.
	# 2. Return the pairs in order.
	var summary: Array = []
	for event: GameEvent in events:
		summary.append([GameEvent.Kind.keys()[event.kind], event.public_details])
	return summary
