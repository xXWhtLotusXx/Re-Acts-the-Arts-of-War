extends GutTest

## Requirements for the engine abilities the Calligrapher and the Dancer need
## (step 2.2). Engine tests: effects are built inline, no card data (V15).


# Requirement: a passive's behaviour can read the event that fired it, so it can
# act on the zones a unit left or passed (the Dancer's Scale trail).
func test_a_passive_reads_the_event_that_fired_it() -> void:
	# Given a passive that fires when unit 1 moves and places a "trail" tile in
	#   the zone named "from" in the event that fired it
	# When unit 1 moves from (1, 1) to (1, 2)
	# Then a "trail" tile is in (1, 1)
	# And outside a trigger (an effect on the chain) the triggering event is null
	fail_test("not implemented: step 2.2")


# Requirement: units moved together shift as one (Flowing Ink, ruling R31).
func test_units_moved_together_shift_as_one() -> void:
	# Given units 1 at (1, 1) and 2 at (1, 2), both in the list, moving
	#   TOWARD_PLAYER_TWO
	# When they move together
	# Then unit 2 is at (1, 3) and unit 1 at (1, 2): unit 1 follows into the
	#   zone unit 2 left
	# And given instead a unit not in the list at (1, 3)
	# Then neither moves (unit 2 is blocked, and unit 1 is behind it), each with
	#   a UNIT_MOVE_FAILED event
	fail_test("not implemented: step 2.2")


# Requirement: a teleport through a row or column isn't blocked, enters only the
# destination, and reports the zones it passed (Diving Step, ruling R24).
func test_teleport_through_reports_passed_zones_and_enters_only_the_destination() -> void:
	# Given unit 1 at (0, 2), unit 2 at (2, 2), and a passive watching units
	#   entering (1, 2) or (2, 2)
	# When unit 1 teleports through to (4, 2)
	# Then it is at (4, 2), the UNIT_MOVED event lists (1, 2), (2, 2) and (3, 2)
	#   as passed, and the passive didn't fire
	# And a teleport to an occupied zone, or one off its row and column, fails
	fail_test("not implemented: step 2.2")


# Requirement: a direction question can offer only some directions, still in
# Direction order.
func test_a_direction_question_can_offer_only_some_directions() -> void:
	# Given an effect asking for a direction among [RIGHT, TOWARD_PLAYER_TWO, LEFT]
	# When it runs
	# Then the question offers TOWARD_PLAYER_TWO, LEFT, RIGHT, in that order,
	#   and not TOWARD_PLAYER_ONE
	fail_test("not implemented: step 2.2")


# Requirement: an effect can ask its player to choose a card from their hand,
# and only that player sees which cards are offered.
func test_an_effect_can_ask_for_a_card_from_its_own_hand() -> void:
	# Given Player 1 holding [&"first_card_a", &"first_card_b"], and an effect
	#   that reads Player 1's hand and asks Player 1 to choose one
	# When it runs
	# Then a CHOOSE_CARD question offers both cards in hand order to Player 1
	# And Player 2's view of the question shows its kind and option count but
	#   not the cards
	fail_test("not implemented: step 2.2")


# Requirement: an Ascended Artist can Descend, and only an Ascended one.
func test_descend_turns_the_artist_back_and_fails_when_not_ascended() -> void:
	# Given Player 1 Ascended
	# When an effect Descends Player 1
	# Then Player 1 is no longer Ascended, with an ARTIST_DESCENDED event
	# And Descending Player 2, who isn't Ascended, fails and records nothing
	fail_test("not implemented: step 2.2")
