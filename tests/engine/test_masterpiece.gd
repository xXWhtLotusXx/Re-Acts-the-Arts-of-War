extends GutTest

## Requirements for the shared Masterpiece zone (step 1.5).


# Requirement: placing puts a supply card into an empty slot.
func test_place_moves_a_card_from_supply_to_an_empty_slot() -> void:
	# Given an empty zone and Player 1's supply [0, 1, 2]
	# When Player 1 places card 1 in slot 3
	# Then slot 3 holds Player 1's card 1 and the supply is [0, 2]
	fail_test("not implemented: step 1.5")


# Requirement: a replaced opponent card goes back to its owner (ruling Q2).
func test_replace_returns_the_opponent_card_to_its_owner() -> void:
	# Given a full zone where slot 0 holds Player 2's card 2
	# When Player 1 replaces slot 0 with their card 0
	# Then slot 0 holds Player 1's card 0, and Player 2's supply contains 2
	fail_test("not implemented: step 1.5")


# Requirement: swapping exchanges any two slots, including an empty one.
func test_swap_exchanges_two_slots() -> void:
	# Given slot 1 holds Player 1's card 2 and slot 4 is empty
	# When slots 1 and 4 are swapped
	# Then slot 1 is empty and slot 4 holds Player 1's card 2
	fail_test("not implemented: step 1.5")


# Requirement: three of a player's cards adjacent and in order complete the
# Masterpiece: they leave the zone and the Artist Ascends (rulebook).
func test_completed_masterpiece_ascends_and_clears_the_cards() -> void:
	# Given Player 1's cards 0 and 1 in slots 1 and 2, card 2 in supply,
	#   slot 3 empty
	# When Player 1 places card 2 in slot 3
	# Then Player 1 is Ascended, slots 1 to 3 are empty, the supply is [0, 1, 2]
	# And an ARTIST_ASCENDED event names Player 1
	fail_test("not implemented: step 1.5")


# Requirement: cards in the wrong order do not complete it.
func test_cards_out_of_order_do_not_complete() -> void:
	# Given Player 1's cards 1, 0, 2 in slots 0, 1, 2
	# Then the Masterpiece is not complete
	fail_test("not implemented: step 1.5")


# Requirement: completing while already Ascended does not Ascend again; the
# cards stay (rulebook).
func test_completing_while_ascended_leaves_cards_in_place() -> void:
	# Given an Ascended Player 1 about to complete their Masterpiece again
	# When they place the last card
	# Then they are still Ascended once, and the three cards stay in the zone
	fail_test("not implemented: step 1.5")
