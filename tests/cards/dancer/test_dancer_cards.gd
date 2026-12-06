extends GutTest

## The Dancer's cards and passives (step 2.4), played through the real rules
## engine with the real card data. Each test quotes its card and includes a case
## where the card should not do something (vetting rule V6).


# Card: SET UP "Place 1 **Scale** token in each of my 3 adjacent zones."
func test_setup_places_a_scale_next_to_him() -> void:
	# Given a new match, the Dancer as Player 2 on (2, 5)
	# When setup runs
	# Then (1, 5), (3, 5) and (2, 4) each hold 1 Scale, and no other zone does
	fail_test("not implemented: step 2.4")


# Passive: "Whenever I move or am moved, place a **Scale** token in every zone I
# move out of, jump over, or pass through."
func test_he_leaves_scales_wherever_he_moves_or_is_moved() -> void:
	# Given the Dancer at (2, 2) with units at (3, 2) and (4, 2) empty beyond
	# When he Jumps RIGHT over (3, 2) to (4, 2)
	# Then (2, 2) and (3, 2) each gain a Scale
	# And when an opponent's effect moves him, he still leaves a Scale behind;
	#   when he swaps, only the zone he left gains one (ruling R26)
	# And when another unit moves, no Scale is placed
	fail_test("not implemented: step 2.4")


# Passive: "When a zone has 3 **Scales**, immediately remove them, then choose
# to either summon a **Dancing Fish** or deal 1 damage to that zone."
func test_a_third_scale_summons_a_fish_or_deals_damage() -> void:
	# Given an empty zone holding 2 Scales that the Dancer is about to leave
	# When he moves out of it and chooses to summon
	# Then the zone holds no Scales and the golden Fish stands there
	# And when the zone is occupied by an opponent's unit and he chooses damage,
	#   that unit is hit; choosing summon there fails and nobody is hit
	fail_test("not implemented: step 2.4")


# Card: The Dancer A, "I **Jump** once in any direction. I then **Jump** once
# again in any direction without backtracking." Cost: EXHAUST ME.
func test_the_dancer_a_jumps_twice_without_backtracking() -> void:
	# Given the Dancer at (2, 2) on an empty board
	# When he plays A and jumps RIGHT, then TOWARD_PLAYER_TWO
	# Then he is at (3, 3), exhausted, with Scales on (2, 2) and (3, 2)
	# And the second question did not offer LEFT (ruling R23)
	fail_test("not implemented: step 2.4")


# Card: The Dancer B, "Progress my **Masterpiece**. I **Jump** once in any
# direction." Cost: EXHAUST ME.
func test_the_dancer_b_progresses_and_jumps() -> void:
	# Given an empty Masterpiece zone
	# When he plays B, places a card, then jumps LEFT
	# Then his card is in the zone and he moved left, leaving a Scale
	# And when he is exhausted, B is not offered
	fail_test("not implemented: step 2.4")


# Card: The Dancer Ascended (Passive), "When I **Ascend**, Place 3 **Frenzy**
# tokens on me, then **Descend** me. I cannot have more than 5 **Frenzy**
# tokens."
func test_ascending_gives_frenzy_then_descends() -> void:
	# Given the Dancer carrying 0 Frenzy
	# When he completes his Masterpiece
	# Then he carries 3 Frenzy and is no longer Ascended
	# And carrying 4 Frenzy when he Ascends, he ends with 5, not 7
	fail_test("not implemented: step 2.4")


# Card: Dancing Fish, "I **Jump** once in the chosen direction. I may then
# spend 1 of the Dancer's **Frenzy** tokens to deal 1 damage to an adjacent
# zone." Cost: EXHAUST ME / CHOOSE A DIRECTION.
func test_a_dancing_fish_jumps_and_may_spend_frenzy_to_hit() -> void:
	# Given a Fish next to the opponent after its jump, and the Dancer carrying
	#   1 Frenzy
	# When it jumps and spends the Frenzy on the opponent's zone
	# Then the opponent takes 1 damage and the Dancer carries 0 Frenzy
	# And with no Frenzy on the Dancer, it jumps but isn't asked to hit
	fail_test("not implemented: step 2.4")


# Card: Pivoting Step, "I swap with an adjacent **Artist or Summon** up to 3
# consecutive times. I cannot swap with the same **Artist or Summon** twice."
func test_pivoting_step_swaps_up_to_three_times_never_the_same_unit_twice() -> void:
	# Given the Dancer with two adjacent units
	# When he swaps with the first, then the second
	# Then each swap leaves a Scale only in the zone he left (ruling R26)
	# And the first unit is not offered again after the first swap
	fail_test("not implemented: step 2.4")


# Card: Diving Step, "I move to an unoccupied zone in my row or column. This
# movement is not blocked by other **Artists and Summons**."
func test_diving_step_teleports_along_a_line_leaving_scales() -> void:
	# Given the Dancer at (0, 2) and a unit at (2, 2)
	# When he dives to (4, 2)
	# Then he is at (4, 2), and (0, 2), (1, 2), (2, 2) and (3, 2) each gain a
	#   Scale (ruling R24)
	# And occupied zones, and zones off his row and column, aren't offered
	fail_test("not implemented: step 2.4")


# Card: Calling Step, "Choose another **Artist or Summon** in my row or column
# and make it **Jump** once towards me. I **Jump** once in any direction."
func test_calling_step_pulls_a_unit_over_him_then_he_jumps() -> void:
	# Given the Dancer at (2, 2) and the opponent's Artist at (2, 3)
	# When Calling Step chooses the opponent, then he jumps LEFT
	# Then the opponent jumped over him to (2, 1), and he is at (1, 2)
	# And units outside his row and column aren't offered
	fail_test("not implemented: step 2.4")


# Card: Converging Step, "Remove up to 7 **Scales** from anywhere on the board.
# If 3 or more **Scales** were removed, summon a **Dancing Fish** in the target
# zone. If 7 **Scales** were removed, I also draw 1 card." Cost: TARGET ANY 1
# ZONE CONTAINING A SCALE.
func test_converging_step_removes_scales_to_summon_and_draw() -> void:
	# Given 7 Scales across the board and a target zone holding one of them
	# When he removes all 7
	# Then a Fish stands in the target zone and he has drawn 1 card
	# And removing only 2 summons nothing and draws nothing; zones without a
	#   Scale can't be targeted
	fail_test("not implemented: step 2.4")
