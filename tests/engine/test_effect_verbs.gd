extends GutTest

## Requirements for the actions card effects use (step 1.4). Each follows the
## rulebook's "resolve as much as you can": an action that can't happen does
## nothing and the effect carries on. The verbs are called on the real context
## directly, so each one's return value can be checked.

var _examples: StateExamples = StateExamples.new()
var _composition: EngineTestComposition = EngineTestComposition.new()


## Fires when any unit enters (1, 2) or (3, 3); its behaviour marks that it ran by
## placing a "marker" tile in (0, 5).
class EntersAWatchedZone extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, _owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Walk every zone the event says a unit entered.
		# 2. Report true as soon as one is (1, 2) or (3, 3); otherwise report false.
		for entered_zone: Vector2i in event.entered_zones().values():
			if entered_zone == Vector2i(1, 2) or entered_zone == Vector2i(3, 3):
				return true
		return false

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new behaviour that places a marker tile.
		return PlaceAMarker.new()


class PlaceAMarker extends CardEffect:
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
		# 1. Place a marker tile in the zone (0, 5).
		context.place_zone_tile(Vector2i(0, 5), &"marker")


# Requirement: moving into an occupied zone or off the board fails (rulebook).
func test_move_into_occupied_zone_or_off_the_board_fails() -> void:
	# Given a unit at (0, 0) and another at (1, 0)
	var state: GameState = _examples.two_player_state()
	_examples.place_unit(state, 0, &"brush", Vector2i(0, 0))
	_examples.place_unit(state, 0, &"brush", Vector2i(1, 0))
	var context: EffectRunContext = _context_over(state, _plain_catalog())

	# When the first is moved RIGHT 1 space, and separately LEFT 1 space
	var moved_right: bool = context.move_unit(1, Direction.Kind.RIGHT, 1)
	var moved_left: bool = context.move_unit(1, Direction.Kind.LEFT, 1)

	# Then it stays at (0, 0) both times, with UNIT_MOVE_FAILED events
	assert_false(moved_right, "Moving into an occupied zone should fail.")
	assert_false(moved_left, "Moving off the board should fail.")
	assert_eq(context.unit(1).zone, Vector2i(0, 0), "The unit should not have moved.")
	assert_eq(_described(context.produced_events()), [
		["UNIT_MOVE_FAILED", {"unit_id": 1, "from": Vector2i(0, 0), "direction": Direction.Kind.RIGHT}],
		["UNIT_MOVE_FAILED", {"unit_id": 1, "from": Vector2i(0, 0), "direction": Direction.Kind.LEFT}],
	], "Each failed move should be reported once.")


# Requirement: a multi-space move goes as far as it can and stops at the first
# blocked zone (ruling R16).
func test_multi_space_move_stops_before_a_blocking_unit() -> void:
	# Given a unit at (0, 0) and a blocker at (0, 3)
	var state: GameState = _examples.two_player_state()
	_examples.place_unit(state, 0, &"brush", Vector2i(0, 0))
	_examples.place_unit(state, 1, &"brush", Vector2i(0, 3))
	var context: EffectRunContext = _context_over(state, _plain_catalog())

	# When the unit moves TOWARD_PLAYER_TWO 3 spaces
	var moved: bool = context.move_unit(1, Direction.Kind.TOWARD_PLAYER_TWO, 3)

	# Then it ends at (0, 2), with two UNIT_MOVED events
	assert_true(moved, "A move that took some steps should succeed.")
	assert_eq(context.unit(1).zone, Vector2i(0, 2), "The unit should stop just before the blocker.")
	assert_eq(_described(context.produced_events()), [
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(0, 0), "to": Vector2i(0, 1), "skipped_zones": []}],
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(0, 1), "to": Vector2i(0, 2), "skipped_zones": []}],
	], "Each step taken should be one UNIT_MOVED.")


# Requirement: a jump skips occupied zones to the first empty one, and fails if
# every zone to the edge is occupied (rulebook).
func test_jump_skips_occupied_zones_and_fails_at_the_edge() -> void:
	# Given a unit at (0, 0) with units at (1, 0) and (2, 0)
	var state: GameState = _examples.two_player_state()
	_examples.place_unit(state, 0, &"brush", Vector2i(0, 0))
	_examples.place_unit(state, 0, &"brush", Vector2i(1, 0))
	_examples.place_unit(state, 1, &"brush", Vector2i(2, 0))
	var context: EffectRunContext = _context_over(state, _plain_catalog())

	# When it jumps RIGHT
	var jumped: bool = context.jump_unit(1, Direction.Kind.RIGHT)

	# Then it lands at (3, 0), and the event lists (1, 0) and (2, 0) as skipped
	assert_true(jumped, "The jump should succeed.")
	assert_eq(context.unit(1).zone, Vector2i(3, 0), "The unit should land on the first empty zone.")
	assert_eq(_described(context.produced_events()), [
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(0, 0), "to": Vector2i(3, 0), "skipped_zones": [Vector2i(1, 0), Vector2i(2, 0)], "jumped": true}],
	], "The jump should report the zones it skipped.")

	# And a jump into the very next zone, which skips nothing, is still marked
	#   as a jump, while a plain move is not
	var open_row: GameState = _examples.two_player_state()
	_examples.place_unit(open_row, 0, &"brush", Vector2i(0, 0))
	var open_context: EffectRunContext = _context_over(open_row, _plain_catalog())
	assert_true(open_context.jump_unit(1, Direction.Kind.RIGHT), "The jump should succeed.")
	assert_true(open_context.move_unit(1, Direction.Kind.RIGHT, 1), "The move should succeed.")
	assert_eq(_described(open_context.produced_events()), [
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(0, 0), "to": Vector2i(1, 0), "skipped_zones": [], "jumped": true}],
		["UNIT_MOVED", {"unit_id": 1, "from": Vector2i(1, 0), "to": Vector2i(2, 0), "skipped_zones": []}],
	], "A jump into the next zone should say it jumped; a plain move shouldn't.")

	# And given units filling (1, 0) to (4, 0), the jump fails
	var full_row: GameState = _examples.two_player_state()
	_examples.place_unit(full_row, 0, &"brush", Vector2i(0, 0))
	for column: int in range(1, Board.WIDTH):
		_examples.place_unit(full_row, 1, &"brush", Vector2i(column, 0))
	var full_row_context: EffectRunContext = _context_over(full_row, _plain_catalog())
	assert_false(full_row_context.jump_unit(1, Direction.Kind.RIGHT), "A jump with no empty zone before the edge should fail.")
	assert_eq(full_row_context.unit(1).zone, Vector2i(0, 0), "The unit should stay where it was.")


# Requirement: swapping counts as entering the new zone (rulebook).
func test_swap_counts_as_entering_and_tokens_travel() -> void:
	# Given unit A with 2 Ink at (1, 1), unit B at (1, 2), and a passive that
	#   marks units entering (1, 2)
	var catalog: InlineCardCatalog = _plain_catalog()
	catalog.artist(&"second_artist").passive_triggers.assign([EntersAWatchedZone.new()])
	var state: GameState = _examples.two_player_state()
	_examples.place_unit(state, 0, &"brush", Vector2i(1, 1))
	_examples.place_unit(state, 1, &"brush", Vector2i(1, 2))
	state.units[1].tokens[&"ink"] = 2
	var context: EffectRunContext = _context_over(state, catalog)

	# When A and B swap
	var swapped: bool = context.swap_units(1, 2)

	# Then A is at (1, 2) still holding 2 Ink, B at (1, 1)
	assert_true(swapped, "The swap should succeed.")
	assert_eq(context.unit(1).zone, Vector2i(1, 2), "A should be in B's old zone.")
	assert_eq(context.unit(1).tokens, {&"ink": 2} as Dictionary[StringName, int], "A's Ink should travel with it.")
	assert_eq(context.unit(2).zone, Vector2i(1, 1), "B should be in A's old zone.")
	# And the swap counts as A entering (1, 2), so the passive fired
	assert_eq(context.produced_events()[0].entered_zones(), {1: Vector2i(1, 2), 2: Vector2i(1, 1)} as Dictionary[int, Vector2i],
			"The swap should count as both units entering their new zones.")
	assert_eq(context.board().zone_tiles.get(Vector2i(0, 5)), &"marker", "The entering passive should have fired.")


# Requirement: summoning places a refreshed unit and is not entering (rulebook).
func test_summon_is_refreshed_and_does_not_trigger_entering() -> void:
	# Given an empty zone (3, 3), a summon left in the pool, and a passive that
	#   marks units entering (3, 3)
	var catalog: InlineCardCatalog = _plain_catalog()
	catalog.artist(&"first_artist").summon_pool[&"spirit"] = 1
	catalog.artist(&"second_artist").passive_triggers.assign([EntersAWatchedZone.new()])
	var context: EffectRunContext = _context_over(_examples.two_player_state(), catalog)

	# When the summon is placed in (3, 3)
	var summoned_id: int = context.summon_unit(0, &"spirit", Vector2i(3, 3))

	# Then it is on the board refreshed, and the passive marked nothing
	assert_eq(summoned_id, 1, "The summon should get the next unit id.")
	var summoned: Unit = context.unit(summoned_id)
	assert_eq(summoned.zone, Vector2i(3, 3), "The summon should be in (3, 3).")
	assert_eq(summoned.kind, Unit.Kind.SUMMON, "The new unit should be a summon.")
	assert_false(summoned.is_exhausted, "A summon should arrive refreshed.")
	assert_false(context.board().zone_tiles.has(Vector2i(0, 5)), "Summoning should not count as entering.")
	assert_eq(_described(context.produced_events()), [
		["UNIT_SUMMONED", {"unit_id": 1, "owner_player": 0, "definition_id": &"spirit", "zone": Vector2i(3, 3)}],
	], "Only the summon should be reported.")


# Requirement: summoning into an occupied zone, or with none left, fails (rulebook).
func test_summon_fails_into_occupied_zone_or_with_empty_pool() -> void:
	# Given an occupied zone, and separately an empty pool (the only spirit is
	#   already on the board)
	var catalog: InlineCardCatalog = _plain_catalog()
	catalog.artist(&"first_artist").summon_pool[&"spirit"] = 1
	var state: GameState = _examples.two_player_state()
	_examples.place_unit(state, 0, &"spirit", Vector2i(2, 2))
	var context: EffectRunContext = _context_over(state, catalog)

	# When a summon is attempted in each case
	var into_occupied: int = context.summon_unit(1, &"spirit", Vector2i(2, 2))
	var from_empty_pool: int = context.summon_unit(0, &"spirit", Vector2i(4, 4))

	# Then it returns -1 and nothing is added to the board
	assert_eq(into_occupied, EffectContext.SUMMON_FAILED, "Summoning into an occupied zone should fail.")
	assert_eq(from_empty_pool, EffectContext.SUMMON_FAILED, "Summoning with none left in the pool should fail.")
	assert_eq(context.units().size(), 1, "No unit should be added.")
	assert_eq(context.produced_events().size(), 0, "Failed summons should report nothing.")


# Requirement: you can't place more tokens than you own (rulebook).
func test_placing_tokens_is_limited_by_the_owner_pool() -> void:
	# Given an owner with 3 Ink tokens, one already lying in a zone, so 2 are left
	var catalog: InlineCardCatalog = _plain_catalog()
	catalog.artist(&"first_artist").token_pool[&"ink"] = 3
	var state: GameState = _examples.two_player_state()
	_examples.place_unit(state, 0, &"brush", Vector2i(2, 2))
	state.board.zone_tokens[Vector2i(4, 4)] = {&"ink": 1}
	var context: EffectRunContext = _context_over(state, catalog)

	# When 3 Ink are added to a unit
	var added: bool = context.add_tokens_to_unit(1, &"ink", 3)

	# Then the unit holds 2, and the pool is empty
	assert_true(added, "Adding some of the tokens should succeed.")
	assert_eq(context.unit(1).tokens, {&"ink": 2} as Dictionary[StringName, int], "Only the 2 left in the pool should be placed.")
	assert_false(context.add_tokens_to_zone(Vector2i(0, 0), &"ink", 1), "With the pool empty, no more Ink can be placed.")
	assert_eq(_described(context.produced_events()), [
		["TOKENS_ADDED", {"unit_id": 1, "token": &"ink", "count": 2}],
	], "The event should report the 2 actually placed.")


# Requirement: a removed summon and its riding tokens go back to their owners'
# pools and can be placed again (rulebook).
func test_removing_a_unit_refills_the_summon_and_token_pools() -> void:
	# Given Player 1's only spirit on the board holding all 2 of Player 1's Ink
	var catalog: InlineCardCatalog = _plain_catalog()
	catalog.artist(&"first_artist").summon_pool[&"spirit"] = 1
	catalog.artist(&"first_artist").token_pool[&"ink"] = 2
	var state: GameState = _examples.two_player_state()
	_examples.place_unit(state, 0, &"spirit", Vector2i(2, 2))
	state.units[1].tokens[&"ink"] = 2
	var context: EffectRunContext = _context_over(state, catalog)
	assert_eq(context.summon_unit(0, &"spirit", Vector2i(4, 4)), EffectContext.SUMMON_FAILED, "With the spirit on the board, the pool should start empty.")

	# When the spirit is removed
	var removed: bool = context.remove_unit(1)

	# Then the spirit can be summoned again and both Ink can be placed again
	assert_true(removed, "Removing the spirit should succeed.")
	var summoned_id: int = context.summon_unit(0, &"spirit", Vector2i(4, 4))
	assert_ne(summoned_id, EffectContext.SUMMON_FAILED, "The removed spirit should be back in the pool.")
	assert_true(context.add_tokens_to_unit(summoned_id, &"ink", 2), "The removed spirit's Ink should be back in the pool.")
	assert_eq(context.unit(summoned_id).tokens, {&"ink": 2} as Dictionary[StringName, int], "Both Ink should be placed.")


# Requirement: exhausting an exhausted unit, or refreshing a refreshed one, fails (rulebook).
func test_exhaust_and_refresh_fail_when_already_in_that_state() -> void:
	# Given an exhausted unit and a refreshed unit
	var state: GameState = _examples.two_player_state()
	_examples.place_unit(state, 0, &"brush", Vector2i(1, 1))
	_examples.place_unit(state, 0, &"brush", Vector2i(3, 3))
	state.units[1].is_exhausted = true
	var context: EffectRunContext = _context_over(state, _plain_catalog())

	# When the exhausted one is exhausted and the refreshed one refreshed
	var exhausted_again: bool = context.exhaust_unit(1)
	var refreshed_again: bool = context.refresh_unit(2)

	# Then both return false and nothing changes
	assert_false(exhausted_again, "Exhausting an exhausted unit should fail.")
	assert_false(refreshed_again, "Refreshing a refreshed unit should fail.")
	assert_true(context.unit(1).is_exhausted, "The exhausted unit should stay exhausted.")
	assert_false(context.unit(2).is_exhausted, "The refreshed unit should stay refreshed.")
	assert_eq(context.produced_events().size(), 0, "Nothing should be reported.")


# Requirement: a zone holds at most one zone tile (rulebook).
func test_second_zone_tile_in_a_zone_fails() -> void:
	# Given a zone tile already in (2, 2)
	var state: GameState = _examples.two_player_state()
	state.board.zone_tiles[Vector2i(2, 2)] = &"mural"
	var context: EffectRunContext = _context_over(state, _plain_catalog())

	# When another tile is placed there
	var placed: bool = context.place_zone_tile(Vector2i(2, 2), &"stage")

	# Then it fails and the first tile remains
	assert_false(placed, "A second tile in the same zone should fail.")
	assert_eq(context.board().zone_tiles[Vector2i(2, 2)], &"mural", "The first tile should remain.")


# --- Helpers ---

func _plain_catalog() -> InlineCardCatalog:
	# Plain-English implementation:
	# 1. Create an empty inline catalog.
	# 2. Add the two plain Artists, each with its own card, and return the catalog.
	var catalog: InlineCardCatalog = InlineCardCatalog.new()
	catalog.add_artist(_composition.plain_artist(&"first_artist", &"first_card"))
	catalog.add_artist(_composition.plain_artist(&"second_artist", &"second_card"))
	return catalog


## A context over a working copy of `state`, as the runner would create it for
## Player 1's effect with no answers.
func _context_over(state: GameState, catalog: CardCatalog) -> EffectRunContext:
	# Plain-English implementation:
	# 1. Build a record of Player 1's tested card effect over `state`.
	# 2. Create an effect context from that record, a copy of `state` and no answers.
	# 3. Return the context.
	var record: ResolutionRecord = _examples.card_effect_record(state, &"tested_card", 0)
	var no_answers: Array[int] = []
	return _composition.build_effect_context_factory(catalog).create_context(record, state.copy(), no_answers)


## Each event as [kind name, public details], for literal comparison.
func _described(events: Array[GameEvent]) -> Array:
	# Plain-English implementation:
	# 1. Turn each event into a pair of its kind name and its public details.
	# 2. Return the pairs in order.
	var summary: Array = []
	for event: GameEvent in events:
		summary.append([GameEvent.Kind.keys()[event.kind], event.public_details])
	return summary
