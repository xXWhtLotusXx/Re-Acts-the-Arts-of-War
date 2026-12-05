extends GutTest

## Requirements for starting a match (step 1.2). Each test builds plain Artists
## inside the test with EngineTestComposition; no card data is loaded.


# Requirement: with a coin flip, the first player comes from the very first
# random draw, before any setup (rulings Q4, R14).
func test_coin_flip_uses_the_first_random_draw() -> void:
	# Given a match setup with COIN_FLIP and seed 81723
	# And a separate generator seeded with 81723
	# When the match starts
	# Then the first player equals that generator's first next_integer_below(2)
	fail_test("not implemented: step 1.2")


# Requirement: match setup can override the coin flip.
func test_first_player_override_is_respected() -> void:
	# Given a match setup with PLAYER_TWO
	# When the match starts
	# Then Player 2 is the first player and the Turn Player
	# And no random draw was used for it
	fail_test("not implemented: step 1.2")


# Requirement: Artist setup runs after the first player is known (ruling R14).
func test_artist_setup_runs_after_the_first_player_is_chosen() -> void:
	# Given two Artists whose setup behaviours record the first player they see
	# When the match starts with PLAYER_TWO
	# Then both setups saw Player 2 as the first player
	fail_test("not implemented: step 1.2")


# Requirement: each Artist starts on their star.
func test_artists_start_on_their_star_zones() -> void:
	# Given two plain Artists
	# When the match starts
	# Then Player 1's Artist is at (2, 0) and Player 2's at (2, 5), refreshed
	fail_test("not implemented: step 1.2")


# Requirement: players with a deck shuffle it and draw 4; players without one draw nothing.
func test_opening_hands_are_four_cards_for_players_with_a_deck() -> void:
	# Given Player 1 with a 30-card deck and Player 2 with no deck
	# When the match starts
	# Then Player 1 holds 4 cards and has 26 left in the deck
	# And Player 2 holds none
	fail_test("not implemented: step 1.2")
