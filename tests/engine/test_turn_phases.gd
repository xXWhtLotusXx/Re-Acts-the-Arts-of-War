extends GutTest

## Requirements for the turn structure (step 1.2): start of turn, Masterpiece,
## Draw, Main, End.


# Requirement: start-of-turn effects resolve before the Masterpiece phase, the
# Turn Player's first (rulebook).
func test_start_of_turn_effects_resolve_turn_player_first() -> void:
	# Given both Artists have a start-of-turn passive that records its owner
	# When a turn starts with Player 1 as the Turn Player
	# Then the record reads [Player 1, Player 2], before any Masterpiece question
	fail_test("not implemented: step 1.2")


# Requirement: the first player skips their Masterpiece phase on turn 1.
func test_first_player_skips_masterpiece_on_their_first_turn() -> void:
	# Given a new match with Player 1 going first
	# When the rules advance to the first question
	# Then the question is not a PROGRESS_MASTERPIECE question
	fail_test("not implemented: step 1.2")


# Requirement: placing a Masterpiece card into an empty slot is required when
# possible (ruling R10), so that question has no "do nothing" option.
func test_masterpiece_placement_offers_no_do_nothing_option() -> void:
	# Given turn 2, an empty slot, and cards in the Turn Player's supply
	# When the Masterpiece phase asks its question
	# Then every option places a card; none is "do nothing"
	fail_test("not implemented: step 1.2")


# Requirement: replacing and swapping are optional ("you may", rulebook).
func test_masterpiece_replace_and_swap_offer_do_nothing() -> void:
	# Given a full Masterpiece zone and a card in the Turn Player's supply
	# When the Masterpiece phase asks its question
	# Then "do nothing" is among the options
	# And given instead all three of the player's cards already placed
	# Then "do nothing" is again among the options
	fail_test("not implemented: step 1.2")


# Requirement: both players draw each Draw phase, the Turn Player first.
func test_both_players_draw_with_the_turn_player_first() -> void:
	# Given a turn where Player 2 is the Turn Player and both have decks
	# When the Draw phase runs
	# Then the CARD_DRAWN events are Player 2's, then Player 1's
	fail_test("not implemented: step 1.2")


# Requirement: a draw at the hand limit of 6 simply fails.
func test_draw_at_hand_limit_fails_without_losing_the_card() -> void:
	# Given Player 1 holds 6 cards with 20 in the deck
	# When the Draw phase runs
	# Then Player 1 still holds 6 cards and 20 remain in the deck
	# And a DRAW_FAILED_HAND_FULL event names Player 1
	fail_test("not implemented: step 1.2")


# Requirement: drawing from an empty deck loses the game immediately.
func test_drawing_from_an_empty_deck_loses() -> void:
	# Given Player 2 has an empty deck and fewer than 6 cards
	# When the Draw phase runs
	# Then the outcome is PLAYER_ONE_WINS and no question is pending
	fail_test("not implemented: step 1.2")


# Requirement: an Artist without a deck never loses for being unable to draw (ruling R4).
func test_artist_without_a_deck_does_not_lose_when_drawing() -> void:
	# Given Player 2's Artist has no deck
	# When the Draw phase runs
	# Then the match is still in progress
	fail_test("not implemented: step 1.2")


# Requirement: the End phase refreshes every exhausted unit of both players,
# then resolves end-of-turn effects, then passes the turn (ruling Q3).
func test_end_phase_refreshes_then_resolves_end_of_turn_effects_then_passes_turn() -> void:
	# Given exhausted units for both players and an end-of-turn passive that
	#   records whether units were refreshed when it ran
	# When the Turn Player passes with an empty chain
	# Then every unit is refreshed, the passive saw them refreshed
	# And the other player is now the Turn Player and turn_number went up by 1
	fail_test("not implemented: step 1.2")
