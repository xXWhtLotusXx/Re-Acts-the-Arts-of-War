extends GutTest

## Requirements for running effects that ask questions mid-resolution (step 1.4,
## re-run with recorded answers). Every expected result here is written out
## literally, so the runner can't pass by agreeing with itself.

const YES: int = 0
const NO: int = 1
const RIGHT: int = 3

var _examples: StateExamples = StateExamples.new()
var _composition: EngineTestComposition = EngineTestComposition.new()


# Inline effects. Card behaviours keep no variables (CardEffect), so every
# number they use is a constant. Unit ids are the ones place_unit hands out: 1,
# then 2, in the order each test places them.

class ChooseDrawMoveMaybeInk extends CardEffect:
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
		# 1. Offer units 1 and 2 to the controlling player and take the chosen unit.
		# 2. Draw one random number below 6 and ignore it.
		# 3. Ask the controlling player for a direction.
		# 4. Move the chosen unit one zone that way.
		# 5. Ask the controlling player whether to add Ink; on yes, add 1 Ink to the chosen unit.
		var candidates: Array[int] = [1, 2]
		var chosen: int = context.choose_unit(context.controlling_player(), candidates, "Which unit moves?")
		context.random_integer_below(6)
		var direction: Direction.Kind = context.choose_direction(context.controlling_player(), "Which way?")
		context.move_unit(chosen, direction, 1)
		if context.choose_yes_or_no(context.controlling_player(), "Add Ink?"):
			context.add_tokens_to_unit(chosen, &"ink", 1)


class MaybeChooseAUnit extends CardEffect:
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
		# 1. Ask the controlling player whether to move a unit.
		# 2. On yes, ask them to choose a unit from a list holding only unit 1.
		if context.choose_yes_or_no(context.controlling_player(), "Move a unit?"):
			var candidates: Array[int] = [1]
			context.choose_unit(context.controlling_player(), candidates, "Which unit?")


## Moves unit 1 into (2, 2), then adds 1 Ink to it.
class MoveIntoWatchedZoneThenInk extends CardEffect:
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
		# 1. Move unit 1 one zone toward Player 2.
		# 2. Add 1 Ink to unit 1.
		context.move_unit(1, Direction.Kind.TOWARD_PLAYER_TWO, 1)
		context.add_tokens_to_unit(1, &"ink", 1)


## Fires when any unit enters (2, 2); the triggered behaviour asks its owner.
class EntersWatchedZone extends TriggerCondition:
	const WATCHED_ZONE: Vector2i = Vector2i(2, 2)

	func fires_on(event: GameEvent, _state: GameState, _owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Report whether any zone the event says a unit entered is the watched zone.
		return event.entered_zones().values().has(WATCHED_ZONE)

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new behaviour that may damage the watched zone.
		return MaybeDamageTheWatchedZone.new()


## "I choose yes or no; on yes, I deal 1 damage to (2, 2)."
class MaybeDamageTheWatchedZone extends CardEffect:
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
		# 1. Ask the controlling player whether to deal 1 damage to (2, 2).
		# 2. On yes, deal damage to the zone (2, 2).
		if context.choose_yes_or_no(context.controlling_player(), "Deal 1 damage to (2, 2)?"):
			var zones: Array[Vector2i] = [Vector2i(2, 2)]
			context.damage_zones(zones)


class MoveAskMoveAskMove extends CardEffect:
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
		# 1. Move unit 1 one zone right.
		# 2. Ask the controlling player the first yes-or-no question.
		# 3. Move unit 1 one zone right again.
		# 4. Ask the second yes-or-no question.
		# 5. Move unit 1 one zone right a third time.
		context.move_unit(1, Direction.Kind.RIGHT, 1)
		context.choose_yes_or_no(context.controlling_player(), "First question")
		context.move_unit(1, Direction.Kind.RIGHT, 1)
		context.choose_yes_or_no(context.controlling_player(), "Second question")
		context.move_unit(1, Direction.Kind.RIGHT, 1)


## "Remove any number of Scales, one zone at a time."
class RemoveScalesOneZoneAtATime extends CardEffect:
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
		# 1. Repeat until the player is done:
		# 2. Gather every zone on the board, in board order, that holds at least one Scale.
		# 3. Ask the controlling player to pick one of those zones or say they are done.
		# 4. If they are done, stop.
		# 5. Otherwise remove every Scale from the picked zone.
		while true:
			var candidates: Array[Dictionary] = []
			for zone: Vector2i in context.board().all_zones_in_order():
				if context.zone_token_count(zone, &"scale") > 0:
					candidates.append({"zone": zone})
			var picked: Dictionary = context.pick_one_or_done(context.controlling_player(), candidates, "Remove Scales from which zone?")
			if picked.is_empty():
				return
			context.remove_tokens_from_zone(picked["zone"], &"scale", context.zone_token_count(picked["zone"], &"scale"))


## Moves unit 1 from (1, 1) to (1, 2), chooses a zone, then adds Ink to the unit
## and deals damage to the chosen zone.
class MoveChooseThenInkAndHit extends CardEffect:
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
		# 1. Move unit 1 one zone toward Player 2.
		# 2. Ask the controlling player to choose (0, 0) or (4, 5).
		# 3. Add 1 Ink to unit 1.
		# 4. Deal damage to the chosen zone.
		context.move_unit(1, Direction.Kind.TOWARD_PLAYER_TWO, 1)
		var zones: Array[Vector2i] = [Vector2i(0, 0), Vector2i(4, 5)]
		var chosen: Vector2i = context.choose_zone(context.controlling_player(), zones, "Which zone is hit?")
		context.add_tokens_to_unit(1, &"ink", 1)
		var hit_zones: Array[Vector2i] = [chosen]
		context.damage_zones(hit_zones)


## Moves unit 1 into (2, 2) (watched by Player 2), asks Player 1 a direction,
## then moves unit 1 that way.
class MoveIntoWatchedZoneAskDirectionMove extends CardEffect:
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
		# 1. Move unit 1 one zone toward Player 2.
		# 2. Ask the controlling player for a direction.
		# 3. Move unit 1 one zone that way.
		context.move_unit(1, Direction.Kind.TOWARD_PLAYER_TWO, 1)
		var direction: Direction.Kind = context.choose_direction(context.controlling_player(), "Which way next?")
		context.move_unit(1, direction, 1)


## Chooses a unit, then calls every action on whatever came back, plus a second
## question that must not be raised.
class ChooseThenUseEveryVerb extends CardEffect:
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
		# 1. Offer units 1 and 2 to the controlling player and take the chosen unit.
		# 2. Draw one random number below 6 and ignore it.
		# 3. Move, jump and teleport the chosen unit, then swap units 1 and 2.
		# 4. Summon a spirit for Player 1 in (0, 5).
		# 5. Add and remove Ink on the chosen unit, add Ink to (0, 0) and remove Ink from (3, 3).
		# 6. Place a mural tile in (1, 1), exhaust the chosen unit and refresh unit 2.
		# 7. Have Player 1 draw a card and discard the first card.
		# 8. Deal damage to the chosen unit's zone, then remove the chosen unit.
		# 9. Ask a later zone question offering only (0, 0), which must never be raised.
		var candidates: Array[int] = [1, 2]
		var chosen: int = context.choose_unit(context.controlling_player(), candidates, "Which unit?")
		context.random_integer_below(6)
		context.move_unit(chosen, Direction.Kind.RIGHT, 1)
		context.jump_unit(chosen, Direction.Kind.RIGHT)
		context.teleport_unit(chosen, Vector2i(4, 4))
		context.swap_units(1, 2)
		context.summon_unit(0, &"spirit", Vector2i(0, 5))
		context.add_tokens_to_unit(chosen, &"ink", 1)
		context.remove_tokens_from_unit(chosen, &"ink", 1)
		context.add_tokens_to_zone(Vector2i(0, 0), &"ink", 1)
		context.remove_tokens_from_zone(Vector2i(3, 3), &"ink", 1)
		context.place_zone_tile(Vector2i(1, 1), &"mural")
		context.exhaust_unit(chosen)
		context.refresh_unit(2)
		context.draw_cards(0, 1)
		context.discard_card(0, &"first_card")
		var hit_zones: Array[Vector2i] = [context.unit(chosen).zone]
		context.damage_zones(hit_zones)
		context.remove_unit(chosen)
		var zones: Array[Vector2i] = [Vector2i(0, 0)]
		context.choose_zone(context.controlling_player(), zones, "A later question")


## Fires when any unit enters (1, 1): adds 1 Scale to (1, 1).
class EntersScaleZone extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, _owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Report whether any zone the event says a unit entered is (1, 1).
		return event.entered_zones().values().has(Vector2i(1, 1))

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new behaviour that adds a Scale to the watched zone.
		return AddScaleToTheWatchedZone.new()


class AddScaleToTheWatchedZone extends CardEffect:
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
		# 1. Add 1 Scale to the zone (1, 1).
		context.add_tokens_to_zone(Vector2i(1, 1), &"scale", 1)


class MoveIntoScaleZoneThenExhaust extends CardEffect:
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
		# 1. Move unit 1 one zone toward Player 2.
		# 2. Exhaust unit 1.
		context.move_unit(1, Direction.Kind.TOWARD_PLAYER_TWO, 1)
		context.exhaust_unit(1)


## Fires when any unit enters (2, 2): the first Artist's adds Ink there, the
## second Artist's adds a Scale there.
class EntersCentreAddsInk extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, _owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Report whether any zone the event says a unit entered is (2, 2).
		return event.entered_zones().values().has(Vector2i(2, 2))

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new behaviour that adds its controller's token to (2, 2).
		return AddTokenToCentre.new()


class EntersCentreAddsScale extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, _owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Report whether any zone the event says a unit entered is (2, 2).
		return event.entered_zones().values().has(Vector2i(2, 2))

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new behaviour that adds its controller's token to (2, 2).
		return AddTokenToCentre.new()


## Adds 1 of its controller's own token to (2, 2): Ink for Player 1, a Scale for
## Player 2.
class AddTokenToCentre extends CardEffect:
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
		# 1. Pick Ink if Player 1 controls this effect, otherwise a Scale.
		# 2. Add 1 of that token to the zone (2, 2).
		var token: StringName = &"ink" if context.controlling_player() == 0 else &"scale"
		context.add_tokens_to_zone(Vector2i(2, 2), token, 1)


## Moves unit 1 one space toward Player 2.
class MoveOneSpace extends CardEffect:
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
		# 1. Move unit 1 one zone toward Player 2.
		context.move_unit(1, Direction.Kind.TOWARD_PLAYER_TWO, 1)


## Chooses one of the units on the board, so its option list depends on the
## board it starts from.
class ChooseAnyUnitOnTheBoard extends CardEffect:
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
		# 1. Collect the id of every unit on the board.
		# 2. Ask the controlling player to choose one of them.
		# 3. Exhaust the chosen unit.
		var candidates: Array[int] = []
		for board_unit: Unit in context.units():
			candidates.append(board_unit.unit_id)
		var chosen: int = context.choose_unit(context.controlling_player(), candidates, "Which unit?")
		context.exhaust_unit(chosen)


# Requirement: an effect with three questions produces exactly its events once,
# and the random number generator advances exactly as the effect directs.
func test_three_question_effect_produces_exact_events_and_random_advance() -> void:
	# Given an inline effect that: chooses a unit, draws one random number,
	#   chooses a direction, moves the unit 1 space, chooses yes or no, and on
	#   yes adds 1 Ink to the unit
	# And units 1 at (1, 1) and 2 at (3, 3), and 20 Ink in Player 1's pool
	var catalog: InlineCardCatalog = _catalog_for(ChooseDrawMoveMaybeInk.new())
	catalog.artist(&"first_artist").token_pool[&"ink"] = 20
	var start: GameState = _examples.two_player_state()
	_examples.place_unit(start, 0, &"brush", Vector2i(1, 1))
	_examples.place_unit(start, 0, &"brush", Vector2i(3, 3))
	var runner: EffectRunner = _composition.build_effect_runner(catalog)

	# When it is resolved with answers [unit 2, RIGHT, yes]
	var answers: Array[int] = [1, RIGHT, YES]
	var outcomes: Array[ResolutionOutcome] = _run_answering(runner, _examples.card_effect_record(start, &"tested_card", 0), answers)

	# Then the events are exactly: UNIT_MOVED (2, (3, 3) -> (4, 3)), TOKENS_ADDED (2, ink, 1)
	assert_eq(outcomes.size(), 4, "Three questions should mean four runs.")
	assert_true(outcomes.back().is_finished, "The last run should finish.")
	assert_eq(_described(_all_reported_events(outcomes)), [
		["UNIT_MOVED", {"unit_id": 2, "from": Vector2i(3, 3), "to": Vector2i(4, 3), "skipped_zones": []}],
		["TOKENS_ADDED", {"unit_id": 2, "token": &"ink", "count": 1}],
	], "The effect should report one move and one Ink, each exactly once.")
	# And the final state equals a hand-written expected state, in which the
	# generator advanced by exactly 1 draw from its starting position
	var expected: GameState = start.copy()
	expected.units[2].zone = Vector2i(4, 3)
	expected.units[2].tokens[&"ink"] = 1
	expected.random_number_generator.next_unsigned_32()
	expected.choices_asked = 3
	assert_eq(outcomes.back().resulting_state.to_dict(), expected.to_dict(),
			"The final state should differ from the start only by the move, the Ink, one random draw and three questions asked.")


# Requirement: a later question can depend on an earlier answer.
func test_branching_effect_asks_the_second_question_only_on_yes() -> void:
	# Given an inline effect: "may I move a unit? If yes, choose a unit"
	var runner: EffectRunner = _composition.build_effect_runner(_catalog_for(MaybeChooseAUnit.new()))
	var start: GameState = _examples.two_player_state()
	_examples.place_unit(start, 0, &"brush", Vector2i(1, 1))
	var record: ResolutionRecord = _examples.card_effect_record(start, &"tested_card", 0)
	var asked: ResolutionOutcome = runner.run(record)

	# When answered "no"
	var after_no: ResolutionOutcome = runner.run(_examples.with_answer(asked.resulting_state.open_resolution, NO))
	# Then the resolution finishes after one question
	assert_true(after_no.is_finished, "Answering no should finish the effect.")

	# And when answered "yes", a CHOOSE_UNIT question follows
	var after_yes: ResolutionOutcome = runner.run(_examples.with_answer(asked.resulting_state.open_resolution, YES))
	assert_false(after_yes.is_finished, "Answering yes should lead to another question.")
	assert_eq(after_yes.raised_choice.kind, PendingChoice.Kind.CHOOSE_UNIT, "The second question should ask for a unit.")


# Requirement: a trigger fired mid-effect resolves at once and may ask the
# opponent; its question comes in order (rulebook: passives interrupt).
func test_nested_trigger_asks_the_opponent_mid_resolution() -> void:
	# Given Player 2's Artist has an inline passive: "when a unit enters (2, 2),
	#   I choose yes or no; on yes, I deal 1 damage to (2, 2)"
	var catalog: InlineCardCatalog = _catalog_for(MoveIntoWatchedZoneThenInk.new())
	catalog.artist(&"second_artist").passive_triggers.assign([EntersWatchedZone.new()])
	catalog.artist(&"first_artist").token_pool[&"ink"] = 20
	# And Player 1's effect moves Player 1's Artist into (2, 2) and then adds 1
	#   Ink to it
	var start: GameState = _artist_at(Vector2i(2, 1))
	var runner: EffectRunner = _composition.build_effect_runner(catalog)

	# When Player 1's effect resolves
	var answers: Array[int] = [YES]
	var outcomes: Array[ResolutionOutcome] = _run_answering(runner, _examples.card_effect_record(start, &"tested_card", 0), answers)

	# Then the next question is CHOOSE_YES_OR_NO answered by Player 2
	assert_eq(outcomes[0].raised_choice.kind, PendingChoice.Kind.CHOOSE_YES_OR_NO, "The trigger should ask yes or no.")
	assert_eq(outcomes[0].raised_choice.answering_player, 1, "Player 2 owns the trigger, so Player 2 should answer.")
	assert_eq(_described(outcomes[0].new_events), [
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(2, 1), "to": Vector2i(2, 2), "skipped_zones": []}],
	], "Only the move should have happened while Player 2 decides.")
	# And after Player 2 answers yes, the hit lands before the Ink is added
	assert_true(outcomes[1].is_finished, "After the trigger's answer the effect should finish.")
	assert_eq(_described(outcomes[1].new_events), [
		["ARTIST_DAMAGED", {"player": 0, "damage": 1, "zone": Vector2i(2, 2)}],
		["TOKENS_ADDED", {"unit_id": 1, "token": &"ink", "count": 1}],
	], "The trigger's hit should come before the outer effect's Ink.")


# Requirement: across a resolution stopped and restarted several times, each
# event is reported exactly once and the count stays in step.
func test_each_event_is_reported_exactly_once_across_answers() -> void:
	# Given an inline effect that moves a unit, asks a first question, moves it
	#   again, asks a second question, and moves it a third time
	var runner: EffectRunner = _composition.build_effect_runner(_catalog_for(MoveAskMoveAskMove.new()))
	var start: GameState = _examples.two_player_state()
	_examples.place_unit(start, 0, &"brush", Vector2i(0, 0))

	# When it starts, then the first answer is given, then the second
	var answers: Array[int] = [YES, YES]
	var outcomes: Array[ResolutionOutcome] = _run_answering(runner, _examples.card_effect_record(start, &"tested_card", 0), answers)

	# Then the three runs report exactly one UNIT_MOVED each, in order, with no repeats
	assert_eq(_described(outcomes[0].new_events), [
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(0, 0), "to": Vector2i(1, 0), "skipped_zones": []}],
	], "The first run should report only the first move.")
	assert_eq(_described(outcomes[1].new_events), [
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(1, 0), "to": Vector2i(2, 0), "skipped_zones": []}],
	], "The second run should report only the second move.")
	assert_eq(_described(outcomes[2].new_events), [
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(2, 0), "to": Vector2i(3, 0), "skipped_zones": []}],
	], "The third run should report only the third move.")
	# And after the first two runs the open record's reported_event_count is 1
	#   and then 2, and after the third the record is closed
	assert_eq(outcomes[0].resulting_state.open_resolution.reported_event_count, 1, "One event should be reported after the first run.")
	assert_eq(outcomes[1].resulting_state.open_resolution.reported_event_count, 2, "Two events should be reported after the second run.")
	assert_null(outcomes[2].resulting_state.open_resolution, "The finished resolution should be closed.")
	assert_null(outcomes[2].resulting_state.pending_choice, "No question should be pending from a finished resolution.")


# Requirement: "any number" choices are a repeated pick-one-or-done question.
func test_pick_one_or_done_repeats_until_done() -> void:
	# Given an inline effect: "remove any number of Scales, one zone at a time"
	#   with Scales in (1, 1), (2, 2) and (3, 3)
	var runner: EffectRunner = _composition.build_effect_runner(_catalog_for(RemoveScalesOneZoneAtATime.new()))
	var start: GameState = _examples.two_player_state()
	start.board.zone_tokens[Vector2i(1, 1)] = {&"scale": 1}
	start.board.zone_tokens[Vector2i(2, 2)] = {&"scale": 2}
	start.board.zone_tokens[Vector2i(3, 3)] = {&"scale": 1}

	# When the answers are (2, 2), then (1, 1), then Done
	var answers: Array[int] = [1, 0, 1]
	var outcomes: Array[ResolutionOutcome] = _run_answering(runner, _examples.card_effect_record(start, &"tested_card", 0), answers)

	# Then each question listed the remaining zones followed by Done
	assert_eq(_option_values(outcomes[0].raised_choice), [
		{"zone": Vector2i(1, 1)}, {"zone": Vector2i(2, 2)}, {"zone": Vector2i(3, 3)}, {"done": true},
	], "The first question should offer all three zones, then Done.")
	assert_eq(_option_values(outcomes[1].raised_choice), [
		{"zone": Vector2i(1, 1)}, {"zone": Vector2i(3, 3)}, {"done": true},
	], "The second question should offer the two remaining zones, then Done.")
	assert_eq(_option_values(outcomes[2].raised_choice), [
		{"zone": Vector2i(3, 3)}, {"done": true},
	], "The third question should offer the last zone, then Done.")
	# And Scales remain only in (3, 3)
	assert_true(outcomes[3].is_finished, "Done should finish the effect.")
	assert_eq(outcomes[3].resulting_state.board.to_dict()["zone_tokens"], {Vector2i(3, 3): {&"scale": 1}},
			"Only the Scale in (3, 3) should remain.")


# Requirement: when a run stops on a question, what happened before it stays and
# is reported once; nothing after it happens.
func test_actions_before_a_question_stay_and_actions_after_it_do_nothing() -> void:
	# Given an inline effect: move Player 1's Artist from (1, 1) to (1, 2),
	#   choose a zone, then add Ink to the Artist and deal damage to the chosen
	#   zone
	var catalog: InlineCardCatalog = _catalog_for(MoveChooseThenInkAndHit.new())
	catalog.artist(&"first_artist").token_pool[&"ink"] = 20
	var start: GameState = _artist_at(Vector2i(1, 1))
	var runner: EffectRunner = _composition.build_effect_runner(catalog)

	# When it runs with no answers
	var stopped: ResolutionOutcome = runner.run(_examples.card_effect_record(start, &"tested_card", 0))

	# Then the outcome is not finished and its question is the zone question
	assert_false(stopped.is_finished, "The run should stop on the zone question.")
	assert_eq(stopped.raised_choice.kind, PendingChoice.Kind.CHOOSE_ZONE, "The question should ask for a zone.")
	# And the unit is at (1, 2) with no Ink, and nobody took damage
	assert_eq(stopped.resulting_state.units[1].zone, Vector2i(1, 2), "The move before the question should stay.")
	assert_eq(stopped.resulting_state.units[1].tokens, {}, "No Ink should be added before the answer.")
	assert_eq([stopped.resulting_state.players[0].damage, stopped.resulting_state.players[1].damage], [0, 0],
			"Nobody should take damage before the answer.")
	# And the only event is UNIT_MOVED (1, 1) -> (1, 2)
	assert_eq(_described(stopped.new_events), [
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(1, 1), "to": Vector2i(1, 2), "skipped_zones": []}],
	], "Only the move should be reported.")

	# And when the zone is answered and the run repeats, the events reported are
	#   only the Ink and the hit, never UNIT_MOVED again
	var finished: ResolutionOutcome = runner.run(_examples.with_answer(stopped.resulting_state.open_resolution, 1))
	assert_eq(_described(finished.new_events), [
		["TOKENS_ADDED", {"unit_id": 1, "token": &"ink", "count": 1}],
		["HIT_ON_EMPTY_ZONE", {"zone": Vector2i(4, 5)}],
	], "The re-run should report only what happened after the question.")


# Requirement: every re-run reproduces the earlier runs exactly: each run's full
# event sequence begins with exactly the previous run's full sequence, and the
# effect's questions and a nested trigger's questions draw from one answer list
# in the order they happen.
func test_each_rerun_reproduces_the_previous_run_events_exactly() -> void:
	# Given an inline effect that moves a unit into a zone watched by Player 2's
	#   passive (which asks Player 2 yes or no), then asks Player 1 a direction,
	#   then moves again
	var catalog: InlineCardCatalog = _catalog_for(MoveIntoWatchedZoneAskDirectionMove.new())
	catalog.artist(&"second_artist").passive_triggers.assign([EntersWatchedZone.new()])
	var start: GameState = _artist_at(Vector2i(2, 1))
	var runner: EffectRunner = _composition.build_effect_runner(catalog)

	# When it starts, Player 2 answers yes, then Player 1 answers RIGHT
	var first_record: ResolutionRecord = _examples.card_effect_record(start, &"tested_card", 0)
	var first_run: ResolutionOutcome = runner.run(first_record)
	var second_record: ResolutionRecord = _examples.with_answer(first_run.resulting_state.open_resolution, YES)
	var second_run: ResolutionOutcome = runner.run(second_record)
	var third_record: ResolutionRecord = _examples.with_answer(second_run.resulting_state.open_resolution, RIGHT)
	var third_run: ResolutionOutcome = runner.run(third_record)

	# Then the questions went to Player 2 and then Player 1, and the answers
	#   recorded were [yes, RIGHT] in that order
	assert_eq(first_run.raised_choice.answering_player, 1, "The trigger's question should come first, to Player 2.")
	assert_eq(second_run.raised_choice.answering_player, 0, "The effect's direction question should come second, to Player 1.")
	assert_eq(third_record.answers, [YES, RIGHT] as Array[int], "The answers should be recorded in the order the questions came.")
	assert_true(third_run.is_finished, "The effect should finish after both answers.")
	# And each run's full event list (before filtering) starts with the previous
	#   run's full event list, event for event
	var previous_full_events: Array = []
	for record: ResolutionRecord in [first_record, second_record, third_record]:
		var full_events: Array = _described(_full_events_of(runner, record))
		assert_eq(full_events.slice(0, previous_full_events.size()), previous_full_events,
				"Each run should begin with exactly the events of the run before it.")
		assert_true(full_events.size() > previous_full_events.size(), "Each run should add at least one event.")
		previous_full_events = full_events


# Requirement: after a stop, verbs change nothing even when card code branches on
# a stand-in value and calls them anyway.
func test_verbs_after_a_stop_change_nothing_even_when_code_uses_stand_ins() -> void:
	# Given an inline effect that chooses a unit, then (using whatever unit it got
	#   back) calls every action, damage included, and asks a later question
	var catalog: InlineCardCatalog = _catalog_for(ChooseThenUseEveryVerb.new())
	catalog.artist(&"first_artist").token_pool[&"ink"] = 20
	catalog.artist(&"first_artist").summon_pool[&"spirit"] = 2
	var start: GameState = _examples.two_player_state()
	_examples.place_unit(start, 0, &"brush", Vector2i(1, 1))
	_examples.place_unit(start, 0, &"brush", Vector2i(3, 3))
	start.units[2].is_exhausted = true
	start.board.zone_tokens[Vector2i(3, 3)] = {&"ink": 2}
	start.players[0].deck.assign([&"first_card"])
	start.players[0].hand.assign([&"first_card"])
	var runner: EffectRunner = _composition.build_effect_runner(catalog)

	# When it runs with no answers
	var stopped: ResolutionOutcome = runner.run(_examples.card_effect_record(start, &"tested_card", 0))

	# Then the question raised is the unit question, not the later one
	assert_eq(stopped.raised_choice.kind, PendingChoice.Kind.CHOOSE_UNIT, "The first question should be the one pending.")
	# And nothing changed: no unit moved, was hit, removed or summoned, no tokens
	#   or tiles were placed, no card moved and no random number was drawn
	var expected: Dictionary = start.to_dict()
	var actual: Dictionary = stopped.resulting_state.to_dict()
	for bookkeeping_key: String in ["choices_asked", "open_resolution", "pending_choice"]:
		expected.erase(bookkeeping_key)
		actual.erase(bookkeeping_key)
	assert_eq(actual, expected, "Nothing after the question should change the state.")
	# And no event was recorded
	assert_eq(stopped.new_events.size(), 0, "No event should be recorded after the question.")
	assert_eq(stopped.resulting_state.choices_asked, 1, "Only one question should have been asked.")


# Requirement: events keep one deterministic order: a trigger's events come right
# after the event that fired it, before the outer effect's next action.
func test_trigger_events_come_right_after_the_event_that_fired_them() -> void:
	# Given a passive: "when a unit enters (1, 1), add 1 Scale to (1, 1)"
	var catalog: InlineCardCatalog = _catalog_for(MoveIntoScaleZoneThenExhaust.new())
	catalog.artist(&"second_artist").passive_triggers.assign([EntersScaleZone.new()])
	catalog.artist(&"second_artist").token_pool[&"scale"] = 20
	# And an effect that moves a unit into (1, 1), then exhausts it
	var start: GameState = _examples.two_player_state()
	_examples.place_unit(start, 0, &"brush", Vector2i(1, 0))
	var runner: EffectRunner = _composition.build_effect_runner(catalog)

	# When the effect resolves
	var resolved: ResolutionOutcome = runner.run(_examples.card_effect_record(start, &"tested_card", 0))

	# Then the events are exactly: UNIT_MOVED into (1, 1), TOKENS_ADDED (Scale,
	#   (1, 1)), UNIT_EXHAUSTED, in that order
	assert_true(resolved.is_finished, "The effect asks nothing, so it should finish.")
	assert_eq(_described(resolved.new_events), [
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(1, 0), "to": Vector2i(1, 1), "skipped_zones": []}],
		["TOKENS_ADDED", {"zone": Vector2i(1, 1), "token": &"scale", "count": 1}],
		["UNIT_EXHAUSTED", {"unit_id": 1}],
	], "The trigger's Scale should come between the move and the exhaust.")


# Requirement: when both players' passives fire on one event, the Turn Player's
# resolve first (ruling R17).
func test_turn_player_passives_resolve_before_the_opponents() -> void:
	# Given both Artists have a passive on a unit entering (2, 2): Player 1's adds
	#   Ink there, Player 2's adds a Scale there
	var catalog: InlineCardCatalog = _catalog_for(MoveOneSpace.new())
	catalog.artist(&"first_artist").passive_triggers.assign([EntersCentreAddsInk.new()])
	catalog.artist(&"first_artist").token_pool[&"ink"] = 20
	catalog.artist(&"second_artist").passive_triggers.assign([EntersCentreAddsScale.new()])
	catalog.artist(&"second_artist").token_pool[&"scale"] = 20
	# And it is Player 2's turn
	var start: GameState = _examples.two_player_state()
	start.turn_player = 1
	_examples.place_unit(start, 0, &"brush", Vector2i(2, 1))
	var runner: EffectRunner = _composition.build_effect_runner(catalog)

	# When a unit moves into (2, 2)
	var resolved: ResolutionOutcome = runner.run(_examples.card_effect_record(start, &"tested_card", 1))

	# Then Player 2's Scale is added before Player 1's Ink
	assert_eq(_described(resolved.new_events), [
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(2, 1), "to": Vector2i(2, 2), "skipped_zones": []}],
		["TOKENS_ADDED", {"zone": Vector2i(2, 2), "token": &"scale", "count": 1}],
		["TOKENS_ADDED", {"zone": Vector2i(2, 2), "token": &"ink", "count": 1}],
	], "The Turn Player's passive should resolve first.")


# Requirement: a setup behaviour may ask a question; setup pauses and continues
# after the answer.
func test_artist_setup_can_pause_on_a_question_and_resume() -> void:
	# Given Player 1's Artist setup asks "where do I summon my spirit?"
	var scripted: ScriptedMatch = ScriptedMatch.new()
	var setup: MatchSetup = MatchSetup.new(ScriptedMatch.FIRST_ARTIST, ScriptedMatch.SECOND_ARTIST, 81723,
			RuleSettings.new(RuleSettings.FirstPlayerSelection.PLAYER_ONE))
	var session: MatchSession = MatchSession.new(_composition.build_rules_engine(scripted.catalog()))

	# When the match starts
	var started: StepResult = session.start(setup)

	# Then the first question is that zone question for Player 1, with no hands
	#   dealt yet, and the open resolution names Player 1 as its controller
	assert_eq(started.state.pending_choice.kind, PendingChoice.Kind.CHOOSE_ZONE, "Setup should ask where the spirit goes.")
	assert_eq(started.state.pending_choice.answering_player, 0, "Player 1 should answer.")
	assert_eq(started.state.open_resolution.kind, ResolutionRecord.Kind.RUNNING_SETUP, "The setup should be the open resolution.")
	assert_eq(started.state.open_resolution.controlling_player, 0, "The open setup should be Player 1's.")
	assert_eq([started.state.players[0].hand.size(), started.state.players[1].hand.size()], [0, 0], "No hands should be dealt yet.")

	# And after it is answered, the spirit is summoned, the rest of setup runs,
	#   then hands are dealt
	var answered: StepResult = session.apply(Command.new(0, started.state.pending_choice.choice_id, 1))
	assert_eq(answered.state.artists_set_up, 2, "Both setups should have finished.")
	assert_eq(_kinds_in_order(answered.events, [GameEvent.Kind.UNIT_SUMMONED, GameEvent.Kind.CARD_DRAWN]).slice(0, 2), ["UNIT_SUMMONED", "CARD_DRAWN"],
			"The spirit should be summoned before any card is dealt.")
	var spirit_zones: Array = []
	for unit_id: int in answered.state.units:
		if answered.state.units[unit_id].definition_id == ScriptedMatch.SPIRIT:
			spirit_zones.append(answered.state.units[unit_id].zone)
	assert_eq(spirit_zones, [Vector2i(3, 1)], "The spirit should be in the chosen zone.")

	# And replaying the same setup and answer in a fresh session gives the same
	#   fingerprint at every step
	var fresh: MatchSession = MatchSession.new(_composition.build_rules_engine(scripted.catalog()))
	assert_eq(fresh.start(setup).state.fingerprint(), started.state.fingerprint(), "The start should be identical.")
	assert_eq(fresh.apply(Command.new(0, started.state.pending_choice.choice_id, 1)).state.fingerprint(), answered.state.fingerprint(),
			"The state after the answer should be identical.")


# Requirement: an open resolution exists exactly when the pending question was
# raised by one, and is closed before any other question is asked.
func test_open_resolution_exists_exactly_while_its_question_is_pending() -> void:
	# Given a scripted match covering setup questions, cost questions,
	#   mid-effect questions, trigger questions, Masterpiece questions and
	#   play-or-pass questions
	var scripted: ScriptedMatch = ScriptedMatch.new()
	var rules: RulesEngine = _composition.build_rules_engine(scripted.catalog())
	var result: StepResult = rules.start_match(scripted.setup(81723))
	var sources_seen: Dictionary[String, bool] = {}
	var answers_given: int = 0

	# When the state is checked after every answer
	while result.state.outcome == GameState.Outcome.IN_PROGRESS and answers_given < ScriptedMatch.MAXIMUM_ANSWERS:
		var state: GameState = result.state
		var is_rules_question: bool = state.pending_choice.kind in [PendingChoice.Kind.PLAY_OR_PASS, PendingChoice.Kind.PROGRESS_MASTERPIECE]
		if is_rules_question:
			# Then whenever it is a Masterpiece or play-or-pass question,
			#   open_resolution is null
			assert_null(state.open_resolution, "A %s question should have no open resolution (answer %d)." % [PendingChoice.Kind.keys()[state.pending_choice.kind], answers_given])
			sources_seen[PendingChoice.Kind.keys()[state.pending_choice.kind]] = true
		else:
			# And whenever the pending question came from a resolution,
			#   open_resolution is set and its record asked this very question
			assert_not_null(state.open_resolution, "An effect's question should have its resolution open (answer %d)." % answers_given)
			if state.open_resolution != null:
				assert_eq(state.open_resolution.asked_choice_fingerprints.size(), state.open_resolution.answers.size() + 1,
						"The open resolution should be waiting on exactly this one question (answer %d)." % answers_given)
				sources_seen[ResolutionRecord.Kind.keys()[state.open_resolution.kind]] = true
		result = rules.apply_answer(state, scripted.answer_for(state))
		assert_eq(result.rejection, StepResult.Rejection.NONE, "Every scripted answer should be accepted (answer %d)." % answers_given)
		if result.rejection != StepResult.Rejection.NONE:
			break
		answers_given += 1

	# And every source of questions came up at least once
	var expected_sources: Array[String] = ["PLAY_OR_PASS", "PROGRESS_MASTERPIECE", "RUNNING_SETUP", "PAYING_COST", "RESOLVING_CHAIN_SLOT", "RESOLVING_TRIGGER"]
	for source: String in expected_sources:
		assert_true(sources_seen.has(source), "The scripted match should ask a %s question." % source)


# Requirement: running a resolution never changes the record it was given.
func test_runner_leaves_the_record_unchanged() -> void:
	# Given a resolution record with one answer, and its to_dict()
	var catalog: InlineCardCatalog = _catalog_for(ChooseDrawMoveMaybeInk.new())
	var start: GameState = _examples.two_player_state()
	_examples.place_unit(start, 0, &"brush", Vector2i(1, 1))
	_examples.place_unit(start, 0, &"brush", Vector2i(3, 3))
	var runner: EffectRunner = _composition.build_effect_runner(catalog)
	var first_run: ResolutionOutcome = runner.run(_examples.card_effect_record(start, &"tested_card", 0))
	var record: ResolutionRecord = _examples.with_answer(first_run.resulting_state.open_resolution, 0)
	var saved_before: Dictionary = record.to_dict()

	# When the runner runs it
	var second_run: ResolutionOutcome = runner.run(record)

	# Then the record's to_dict() is unchanged
	assert_false(second_run.is_finished, "The effect should stop on its next question.")
	assert_eq(record.to_dict(), saved_before, "Running a record must not change it.")


# Requirement: a recorded answer is never applied to a different question than
# the one it was given to (fifth stub review): the re-run reports a mismatch
# loudly and applies nothing.
func test_rerun_reaching_a_different_question_reports_a_mismatch() -> void:
	# Given an effect that offers every unit on the board, asked and answered
	#   with units 1 and 2 on the board
	var runner: EffectRunner = _composition.build_effect_runner(_catalog_for(ChooseAnyUnitOnTheBoard.new()))
	var start: GameState = _examples.two_player_state()
	_examples.place_unit(start, 0, &"brush", Vector2i(1, 1))
	_examples.place_unit(start, 0, &"brush", Vector2i(3, 3))
	var asked: ResolutionOutcome = runner.run(_examples.card_effect_record(start, &"tested_card", 0))
	var answered: ResolutionRecord = _examples.with_answer(asked.resulting_state.open_resolution, 1)

	# When the re-run starts from a board with a third unit, so the same
	#   question now has a different option list
	var changed_start: GameState = start.copy()
	_examples.place_unit(changed_start, 0, &"brush", Vector2i(4, 4))
	answered.starting_state = changed_start.to_dict()
	var rerun: ResolutionOutcome = runner.run(answered)

	# Then the outcome reports a replay mismatch and carries no state
	assert_true(rerun.is_replay_mismatch, "A different question should be reported as a replay mismatch.")
	assert_null(rerun.resulting_state, "Nothing should be applied after a mismatch.")
	assert_eq(rerun.new_events.size(), 0, "No events should be reported after a mismatch.")
	# And the error names what went wrong
	assert_push_error("Replay mismatch", "The mismatch should be reported loudly.")


# Requirement: a re-run that ends without using every recorded answer took a
# different path, so it is a mismatch, not a quiet success.
func test_rerun_leaving_an_answer_unused_reports_a_mismatch() -> void:
	# Given "may I move a unit? If yes, choose a unit", answered yes and then
	#   unit 1
	var runner: EffectRunner = _composition.build_effect_runner(_catalog_for(MaybeChooseAUnit.new()))
	var start: GameState = _examples.two_player_state()
	_examples.place_unit(start, 0, &"brush", Vector2i(1, 1))
	var asked: ResolutionOutcome = runner.run(_examples.card_effect_record(start, &"tested_card", 0))
	var after_yes: ResolutionOutcome = runner.run(_examples.with_answer(asked.resulting_state.open_resolution, YES))
	var answered: ResolutionRecord = _examples.with_answer(after_yes.resulting_state.open_resolution, 0)

	# When the first answer is changed to no, so the unit answer is never used
	answered.answers[0] = NO
	var rerun: ResolutionOutcome = runner.run(answered)

	# Then the re-run reports a mismatch and applies nothing
	assert_true(rerun.is_replay_mismatch, "An unused answer should be reported as a replay mismatch.")
	assert_null(rerun.resulting_state, "Nothing should be applied after a mismatch.")
	assert_push_error("Replay mismatch", "The mismatch should be reported loudly.")


# Requirement: an answer outside its question's options is never applied.
func test_rerun_with_an_out_of_range_answer_reports_a_mismatch() -> void:
	# Given a yes-or-no question (two options)
	var runner: EffectRunner = _composition.build_effect_runner(_catalog_for(MaybeChooseAUnit.new()))
	var start: GameState = _examples.two_player_state()
	_examples.place_unit(start, 0, &"brush", Vector2i(1, 1))
	var asked: ResolutionOutcome = runner.run(_examples.card_effect_record(start, &"tested_card", 0))

	# When it is answered with option 5
	var rerun: ResolutionOutcome = runner.run(_examples.with_answer(asked.resulting_state.open_resolution, 5))

	# Then the re-run reports a mismatch and applies nothing
	assert_true(rerun.is_replay_mismatch, "An out-of-range answer should be reported as a replay mismatch.")
	assert_null(rerun.resulting_state, "Nothing should be applied after a mismatch.")
	assert_push_error("Replay mismatch", "The mismatch should be reported loudly.")


# Requirement: a re-run whose already-reported events come out different is a
# mismatch, even when every question is the same (the table would otherwise
# keep showing something that didn't happen).
func test_rerun_with_different_reported_events_reports_a_mismatch() -> void:
	# Given "move, ask, move, ask, move" stopped at its first question after
	#   moving unit 1 from (0, 0) to (1, 0)
	var runner: EffectRunner = _composition.build_effect_runner(_catalog_for(MoveAskMoveAskMove.new()))
	var start: GameState = _examples.two_player_state()
	_examples.place_unit(start, 0, &"brush", Vector2i(0, 0))
	var asked: ResolutionOutcome = runner.run(_examples.card_effect_record(start, &"tested_card", 0))
	var answered: ResolutionRecord = _examples.with_answer(asked.resulting_state.open_resolution, YES)

	# When the re-run starts with unit 1 in (0, 3) instead, so the same questions
	#   come but the first move is different
	var changed_start: GameState = start.copy()
	changed_start.units[1].zone = Vector2i(0, 3)
	answered.starting_state = changed_start.to_dict()
	var rerun: ResolutionOutcome = runner.run(answered)

	# Then the re-run reports a mismatch and applies nothing
	assert_true(rerun.is_replay_mismatch, "Different already-reported events should be a replay mismatch.")
	assert_null(rerun.resulting_state, "Nothing should be applied after a mismatch.")
	assert_push_error("Replay mismatch", "The mismatch should be reported loudly.")


# Requirement: a re-run producing fewer events than were already reported
# diverged; carrying on would report events twice later.
func test_rerun_with_fewer_events_than_reported_reports_a_mismatch() -> void:
	# Given a run stopped after one move, whose record claims 5 events reported
	var runner: EffectRunner = _composition.build_effect_runner(_catalog_for(MoveAskMoveAskMove.new()))
	var start: GameState = _examples.two_player_state()
	_examples.place_unit(start, 0, &"brush", Vector2i(0, 0))
	var asked: ResolutionOutcome = runner.run(_examples.card_effect_record(start, &"tested_card", 0))
	var record: ResolutionRecord = ResolutionRecord.from_dict(asked.resulting_state.open_resolution.to_dict())
	record.reported_event_count = 5

	# When it is re-run
	var rerun: ResolutionOutcome = runner.run(record)

	# Then the re-run reports a mismatch and applies nothing
	assert_true(rerun.is_replay_mismatch, "Fewer events than were reported should be a replay mismatch.")
	assert_null(rerun.resulting_state, "Nothing should be applied after a mismatch.")
	assert_push_error("Replay mismatch", "The mismatch should be reported loudly.")


# --- Helpers ---

## A plain start with Player 1's Artist as unit 1 in `zone`.
func _artist_at(zone: Vector2i) -> GameState:
	# Plain-English implementation:
	# 1. Start from the plain two-player example state.
	# 2. Place Player 1's Artist as unit 1 in `zone`, ready.
	# 3. Set the next unit id to 2 and return the state.
	var start: GameState = _examples.two_player_state()
	start.units[1] = _examples.unit(1, 0, &"first_artist", Unit.Kind.ARTIST, zone, false, {})
	start.next_unit_id = 2
	return start


func _kinds_in_order(events: Array[GameEvent], kinds: Array) -> Array:
	# Plain-English implementation:
	# 1. Walk the events in order.
	# 2. Keep the kind name of each event whose kind is in `kinds`.
	# 3. Return those names.
	var names: Array = []
	for event: GameEvent in events:
		if kinds.has(event.kind):
			names.append(GameEvent.Kind.keys()[event.kind])
	return names


func _catalog_for(behaviour: CardEffect) -> InlineCardCatalog:
	# Plain-English implementation:
	# 1. Create an empty inline catalog.
	# 2. Add the two plain Artists, each with its own card.
	# 3. Add a tested card carrying `behaviour` and return the catalog.
	var catalog: InlineCardCatalog = InlineCardCatalog.new()
	catalog.add_artist(_composition.plain_artist(&"first_artist", &"first_card"))
	catalog.add_artist(_composition.plain_artist(&"second_artist", &"second_card"))
	catalog.add_card(_examples.card_with_effect(&"tested_card", behaviour))
	return catalog


## Runs `record`, then answers each question in turn with the next of `answers`,
## returning every run's outcome in order. Stops early if a run finishes.
func _run_answering(runner: EffectRunner, record: ResolutionRecord, answers: Array[int]) -> Array[ResolutionOutcome]:
	# Plain-English implementation:
	# 1. Run the record once and keep its outcome.
	# 2. For each answer, stop if the last run finished; otherwise run again with the
	#    open resolution plus that answer, and keep the outcome.
	# 3. Return every outcome in order.
	var outcomes: Array[ResolutionOutcome] = [runner.run(record)]
	for answer: int in answers:
		if outcomes.back().is_finished:
			break
		outcomes.append(runner.run(_examples.with_answer(outcomes.back().resulting_state.open_resolution, answer)))
	return outcomes


## Every event a run of `record` produces, with nothing marked as already
## reported.
func _full_events_of(runner: EffectRunner, record: ResolutionRecord) -> Array[GameEvent]:
	# Plain-English implementation:
	# 1. Copy the record through its saved form.
	# 2. Mark none of its events as already reported.
	# 3. Run the copy and return every event it produces.
	var unfiltered: ResolutionRecord = ResolutionRecord.from_dict(record.to_dict())
	unfiltered.reported_event_count = 0
	return runner.run(unfiltered).new_events


func _all_reported_events(outcomes: Array[ResolutionOutcome]) -> Array[GameEvent]:
	# Plain-English implementation:
	# 1. Join the new events of every outcome, in order, and return them.
	var events: Array[GameEvent] = []
	for outcome: ResolutionOutcome in outcomes:
		events.append_array(outcome.new_events)
	return events


## Each event as [kind name, public details], for literal comparison.
func _described(events: Array[GameEvent]) -> Array:
	# Plain-English implementation:
	# 1. Turn each event into a pair of its kind name and its public details.
	# 2. Return the pairs in order.
	var summary: Array = []
	for event: GameEvent in events:
		summary.append([GameEvent.Kind.keys()[event.kind], event.public_details])
	return summary


func _option_values(question: PendingChoice) -> Array:
	# Plain-English implementation:
	# 1. Collect the value of each of the question's options, in order, and return them.
	var values: Array = []
	for option: ChoiceOption in question.options:
		values.append(option.value)
	return values
