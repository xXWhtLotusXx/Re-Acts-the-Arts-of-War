extends GutTest

## Requirements for the React Chain (step 1.3). Effects are small CardEffect
## classes defined inside each test: for example a "strike" Intention that
## targets a zone and deals 1 damage there, and a "dodge" Reaction that chooses a
## direction and moves its owner's Artist 1 space.


# Requirement: an Intention can start a chain only from the Turn Player, and
# only when the chain is empty (rulebook).
func test_only_the_turn_player_may_start_a_chain() -> void:
	# Given an empty chain and both players holding an inline Intention
	# When the Turn Player is asked PLAY_OR_PASS
	# Then their Intention is offered
	# And when a chain is building, no Intention is offered to either player
	fail_test("not implemented: step 1.3")


# Requirement: Reactions fill the next slot in order.
func test_reactions_fill_the_next_slot() -> void:
	# Given a strike Intention in slot 1
	# When Player 2 reacts with a dodge, then Player 1 reacts with a dodge
	# Then the slots are 1 (strike, Player 1), 2 (dodge, Player 2), 3 (dodge, Player 1)
	fail_test("not implemented: step 1.3")


# Requirement: the chain resolves last in, first out, from the highest slot to 1.
func test_chain_resolves_last_in_first_out() -> void:
	# Given strike (slot 1), dodge by Player 2 (slot 2), shove by Player 1 (slot 3)
	# When both players pass back to back
	# Then CHAIN_SLOT_RESOLVED events arrive for slots 3, 2, 1 in that order
	fail_test("not implemented: step 1.3")


# Requirement: a pass is not final; a player who passed may react again after
# the opponent reacts (ruling Q1, Chris Lin).
func test_player_who_passed_may_react_again() -> void:
	# Given Player 1 starts a chain and Player 2 passes
	# When Player 1 reacts to their own Intention
	# Then Player 2 is asked PLAY_OR_PASS again, with their Reactions offered
	fail_test("not implemented: step 1.3")


# Requirement: the chain resolves only after two passes in a row.
func test_two_passes_in_a_row_start_resolution() -> void:
	# Given a strike Intention in slot 1
	# When Player 2 passes and then Player 1 passes
	# Then the chain resolves and is cleared
	fail_test("not implemented: step 1.3")


# Requirement: the chain resolves as soon as it holds 5 cards.
func test_chain_resolves_immediately_at_five_cards() -> void:
	# Given players alternately adding dodges until there are 5 cards
	# When the fifth card's cost is paid
	# Then the chain resolves without asking anyone PLAY_OR_PASS
	fail_test("not implemented: step 1.3")


# Requirement: costs are paid immediately, and the target is kept on the slot.
func test_cost_is_paid_when_played_and_target_is_stored_on_the_slot() -> void:
	# Given a strike whose cost asks for a target zone
	# When Player 1 plays it and chooses (2, 4)
	# Then slot 1 has target zone (2, 4) before Player 2 is asked anything
	fail_test("not implemented: step 1.3")


# Requirement: targets are zones, read at resolution; a target that moves away
# is missed (rulebook).
func test_target_that_moves_away_before_resolution_is_missed() -> void:
	# Given Player 1's strike targets Player 2's zone (2, 4)
	# And Player 2 reacts with a dodge to the right
	# When both pass and the chain resolves
	# Then the dodge resolves first, the strike hits the now-empty zone (2, 4)
	# And Player 2 has 0 damage, with a HIT_ON_EMPTY_ZONE event for (2, 4)
	fail_test("not implemented: step 1.3")


# Requirement: an effect that can't pay its cost is not offered.
func test_unpayable_effect_is_not_offered() -> void:
	# Given an Ability effect whose cost exhausts its unit, which is exhausted
	# When its owner is asked PLAY_OR_PASS
	# Then that effect is not among the options
	fail_test("not implemented: step 1.3")


# Requirement: the turn continues after a chain resolves; the Turn Player may
# start another, and the turn ends only when they decline (rulebook).
func test_turn_continues_until_the_turn_player_declines_a_new_chain() -> void:
	# Given a chain has just resolved and cleared
	# When the rules advance
	# Then the Turn Player is asked PLAY_OR_PASS with an empty chain
	# And when they pass, the End phase runs
	fail_test("not implemented: step 1.3")


# Requirement: an Action card goes to its owner's discard pile after resolving;
# an Ability card stays with its owner.
func test_action_cards_are_discarded_and_ability_cards_return() -> void:
	# Given an Action Intention and an Ability Reaction on the chain
	# When the chain resolves
	# Then the Action card is in its owner's discard pile
	# And the Ability card can be offered again (once its unit is refreshed)
	fail_test("not implemented: step 1.3")
