extends GutTest

## Requirements for damage and the end of the game (step 1.5). Each test asserts
## the literal resulting board.


# Requirement: damage hits a zone, so a player can hurt their own units (ruling R2).
func test_damage_to_a_zone_hits_the_attacker_own_unit() -> void:
	# Given Player 1's own summon stands in (1, 1)
	# When Player 1's effect damages (1, 1)
	# Then the summon is removed
	fail_test("not implemented: step 1.5")


# Requirement: a Block token prevents one hit and is removed (rulebook, ruling R7).
func test_block_token_prevents_one_hit_and_is_removed() -> void:
	# Given Player 2's Artist in (2, 4) with one Block token in that zone
	# When (2, 4) is hit once
	# Then Player 2 has 0 damage and the zone has no Block token
	# And a HIT_PREVENTED event names (2, 4)
	fail_test("not implemented: step 1.5")


# Requirement: two hits on one zone from one effect are two hits; one Block stops
# only the first (ruling R7).
func test_two_hits_on_one_block_deal_one_damage() -> void:
	# Given Player 2's Artist in (2, 4) with one Block token there
	# When one effect hits (2, 4) twice
	# Then Player 2 has exactly 1 damage and no Block token remains
	fail_test("not implemented: step 1.5")


# Requirement: any hit removes a summon; its tokens return to their owners and
# the summon returns to its owner's pool (rulebook).
func test_hit_removes_a_summon_and_returns_its_tokens() -> void:
	# Given Player 1's summon in (3, 3) carrying 2 of Player 2's Ink tokens
	# When (3, 3) is hit
	# Then the summon is gone, Player 2's Ink pool grew by 2
	# And Player 1 can summon it again
	fail_test("not implemented: step 1.5")


# Requirement: an Artist hit takes 1 damage (one Masterpiece card face down).
func test_artist_hit_adds_one_damage() -> void:
	# Given Player 2's Artist with 0 damage
	# When its zone is hit
	# Then Player 2 has 1 damage and an ARTIST_DAMAGED event names Player 2
	fail_test("not implemented: step 1.5")


# Requirement: the game ends the moment an Artist reaches 3 damage.
func test_third_damage_ends_the_game_immediately() -> void:
	# Given Player 2 has 2 damage and a 3-slot chain is resolving
	# When slot 3 deals Player 2 their third damage
	# Then the outcome is PLAYER_ONE_WINS, no question is pending
	# And slots 2 and 1 never resolve
	fail_test("not implemented: step 1.5")


# Requirement: if one effect brings both Artists to 3 damage, it's a tie (rulebook).
func test_simultaneous_lethal_hits_from_one_effect_tie() -> void:
	# Given both players have 2 damage
	# When one effect hits both Artists' zones
	# Then the outcome is TIE
	fail_test("not implemented: step 1.5")
