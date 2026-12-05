extends GutTest

## Requirements for the actions card effects use (step 1.4). Each follows the
## rulebook's "resolve as much as you can": an action that can't happen does
## nothing and the effect carries on.


# Requirement: moving into an occupied zone or off the board fails (rulebook).
func test_move_into_occupied_zone_or_off_the_board_fails() -> void:
	# Given a unit at (0, 0) and another at (1, 0)
	# When the first is moved RIGHT 1 space, and separately LEFT 1 space
	# Then it stays at (0, 0) both times, with UNIT_MOVE_FAILED events
	fail_test("not implemented: step 1.4")


# Requirement: a multi-space move stops at the first blocked zone.
func test_multi_space_move_stops_before_a_blocking_unit() -> void:
	# Given a unit at (0, 0) and a blocker at (0, 3)
	# When the unit moves TOWARD_PLAYER_TWO 3 spaces
	# Then it ends at (0, 2), with two UNIT_MOVED events
	fail_test("not implemented: step 1.4")


# Requirement: a jump skips occupied zones to the first empty one, and fails if
# every zone to the edge is occupied (rulebook).
func test_jump_skips_occupied_zones_and_fails_at_the_edge() -> void:
	# Given a unit at (0, 0) with units at (1, 0) and (2, 0)
	# When it jumps RIGHT
	# Then it lands at (3, 0), and the event lists (1, 0) and (2, 0) as skipped
	# And given units filling (1, 0) to (4, 0), the jump fails
	fail_test("not implemented: step 1.4")


# Requirement: swapping counts as entering the new zone (rulebook).
func test_swap_counts_as_entering_and_tokens_travel() -> void:
	# Given unit A with 2 Ink at (1, 1), unit B at (1, 2), and a passive that
	#   records units entering (1, 2)
	# When A and B swap
	# Then A is at (1, 2) still holding 2 Ink, B at (1, 1)
	# And the passive recorded A entering (1, 2)
	fail_test("not implemented: step 1.4")


# Requirement: summoning places a refreshed unit and is not entering (rulebook).
func test_summon_is_refreshed_and_does_not_trigger_entering() -> void:
	# Given an empty zone (3, 3), a summon left in the pool, and a passive that
	#   records units entering (3, 3)
	# When the summon is placed in (3, 3)
	# Then it is on the board refreshed, and the passive recorded nothing
	fail_test("not implemented: step 1.4")


# Requirement: summoning into an occupied zone, or with none left, fails (rulebook).
func test_summon_fails_into_occupied_zone_or_with_empty_pool() -> void:
	# Given an occupied zone, and separately an empty pool
	# When a summon is attempted in each case
	# Then it returns -1 and nothing is added to the board
	fail_test("not implemented: step 1.4")


# Requirement: you can't place more tokens than you own (rulebook).
func test_placing_tokens_is_limited_by_the_owner_pool() -> void:
	# Given an owner with 2 Ink tokens left in their pool
	# When 3 Ink are added to a unit
	# Then the unit holds 2, and the pool is empty
	fail_test("not implemented: step 1.4")


# Requirement: exhausting an exhausted unit, or refreshing a refreshed one, fails (rulebook).
func test_exhaust_and_refresh_fail_when_already_in_that_state() -> void:
	# Given an exhausted unit and a refreshed unit
	# When the exhausted one is exhausted and the refreshed one refreshed
	# Then both return false and nothing changes
	fail_test("not implemented: step 1.4")


# Requirement: a zone holds at most one zone tile (rulebook).
func test_second_zone_tile_in_a_zone_fails() -> void:
	# Given a zone tile already in (2, 2)
	# When another tile is placed there
	# Then it fails and the first tile remains
	fail_test("not implemented: step 1.4")
