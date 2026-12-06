extends GutTest

## The Calligrapher's cards (step 2.3), played through the real rules engine with
## the real card data. Each test quotes its card and includes a case where the
## card should not do something (vetting rule V6).


# Card: SET UP "Summon a **Sealbrush Spirit** in a zone adjacent [adjacent icon]
# to me."
func test_setup_summons_a_spirit_next_to_her() -> void:
	# Given a new match, the Calligrapher as Player 1 on (2, 0)
	# When setup asks where, and she answers (2, 1)
	# Then the blue Sealbrush Spirit stands refreshed in (2, 1)
	# And the question offered only (1, 0), (3, 0) and (2, 1), not (2, 2) or any
	#   zone off the board
	fail_test("not implemented: step 2.3")


# Card: The Calligrapher A, "I **Ink** every single **Artist and Summon** on the
# board, including my opponent's **Artists and Summons**." Cost: EXHAUST ME.
func test_the_calligrapher_a_inks_every_unit() -> void:
	# Given the Calligrapher, a Sealbrush Spirit and the opponent's Artist on the
	#   board, none Inked
	# When she plays A
	# Then she is exhausted and each of the 3 units carries exactly 1 Ink: 3 of
	#   her 20 Ink used, 17 left, with no question asked
	# And when only 2 of her Ink are left for those 3 units, she is asked which
	#   unit gets each one, and the third unit gets none (ruling R32)
	# And when she is already exhausted, A is not offered
	fail_test("not implemented: step 2.3")


# Card: The Calligrapher B, "Progress my **Masterpiece**. I summon a
# **Sealbrush Spirit** in an adjacent zone [adjacent icon]." Cost: EXHAUST ME.
func test_the_calligrapher_b_progresses_and_summons() -> void:
	# Given one Spirit already on the board and an empty Masterpiece zone
	# When she plays B, places a Masterpiece card, then chooses an empty zone
	#   adjacent to her
	# Then her card is in the Masterpiece zone and the green Spirit stands there
	# And when all four Spirits are already on the board, the progress still
	#   happens and the summon fails (ruling R29)
	fail_test("not implemented: step 2.3")


# Card: The Calligrapher Ascended (Reaction), "Each **Inked Sealbrush Spirit**
# deals 1 damage to all adjacent zones [adjacent icon]. This does not damage me
# or my **Summons**. Then remove all **Inked Sealbrush Spirits** and **Descend**
# me." Cost: EXHAUST ME.
func test_the_ascended_calligrapher_detonates_inked_spirits() -> void:
	# Given the Ascended Calligrapher, two Inked Spirits that both touch the
	#   opponent's Artist's zone, one un-Inked Spirit, and one Inked Spirit next
	#   to the Calligrapher
	# When she plays the Reaction
	# Then the opponent's Artist takes 2 damage (one hit per Inked Spirit,
	#   ruling R28), the Calligrapher and her Spirits take none, the Inked
	#   Spirits are removed, the un-Inked one stays, and she is no longer
	#   Ascended
	fail_test("not implemented: step 2.3")


# Card: Sealbrush Spirit A, "I move 1 space [adjacent icon]." Cost: EXHAUST ME.
func test_sealbrush_spirit_a_moves_one_space() -> void:
	# Given a refreshed Spirit at (1, 1)
	# When its A resolves with the direction RIGHT
	# Then it is at (2, 1), exhausted
	# And when the Spirit was removed before its card resolved, nothing moves
	#   (ruling R25)
	fail_test("not implemented: step 2.3")


# Card: Sealbrush Spirit B, "If I am **Inked**, I deal 1 damage to the target
# zone [target-zone icon]." Cost: EXHAUST ME / TARGET AN ADJACENT ZONE.
func test_sealbrush_spirit_b_hits_only_when_inked_at_resolution() -> void:
	# Given an Inked Spirit next to the opponent's Artist, targeting its zone
	# When B resolves
	# Then the opponent takes 1 damage
	# And when an Aligning Ink resolved first and removed the Spirit's Ink, B
	#   deals no damage ("if they're inked at resolution")
	fail_test("not implemented: step 2.3")


# Card: Sheathing Respite, "I draw 2 cards, then end my turn." Cost: DISCARD 1
# CARD / REMOVE 2 INKS FROM 1 ZONE.
func test_sheathing_respite_draws_two_and_ends_the_turn() -> void:
	# Given a unit carrying 2 Ink and 2 cards in hand
	# When she plays it, discards one card and takes the 2 Ink
	# Then she has drawn 2, the unit has no Ink, and once the chain resolves the
	#   turn passes to the opponent
	# And when no unit carries 2 Ink (only 1 each on two units), it is not
	#   offered (ruling R27)
	fail_test("not implemented: step 2.3")


# Card: Flowing Ink, "**Ink** any 1 **Artist or Summon**. Move all **Inked
# Artists and Summons** 1 space in the chosen direction simultaneously (if they
# are able to do so)." Cost: CHOOSE A DIRECTION.
func test_flowing_ink_moves_all_inked_units_together() -> void:
	# Given Inked units at (1, 1) and (1, 2), an un-Inked unit at (3, 3), and
	#   the direction TOWARD_PLAYER_TWO
	# When Flowing Ink Inks the unit at (3, 3) and resolves
	# Then all three move one row up: (1, 2), (1, 3), (3, 4) (ruling R31)
	# And an Inked unit with an un-Inked unit in front of it doesn't move
	fail_test("not implemented: step 2.3")


# Card: Aligning Ink, "**Ink** any 1 **Artist or Summon**. I may remove 2
# **Ink** from 1 **Artist or Summon** to exhaust it OR remove 3 **Ink** to
# refresh it."
func test_aligning_ink_exhausts_or_refreshes_with_ink() -> void:
	# Given the opponent's refreshed Artist carrying 1 Ink
	# When Aligning Ink Inks it and removes 2 Ink to exhaust it
	# Then it is exhausted with 0 Ink (the Ink just placed counted, ruling R30)
	# And a unit that already exhausted itself is not offered to be exhausted
	#   (the card's note)
	fail_test("not implemented: step 2.3")


# Card: Closing Ink, "**Ink** any 1 **Artist or Summon**. I may remove 1 **Ink**
# from 1 **Artist or Summon** to move it 1 space in the chosen direction OR
# remove 3 **ink** to move it 2 spaces in the chosen direction." Cost: CHOOSE A
# DIRECTION.
func test_closing_ink_moves_a_unit_for_ink() -> void:
	# Given a unit carrying 2 Ink at (1, 1) and the direction RIGHT
	# When Closing Ink Inks it (3 Ink) and removes 3 to move it 2 spaces
	# Then it is at (3, 1) with 0 Ink
	# And with a unit in (3, 1) it stops at (2, 1) (ruling R16); with only 0 Ink
	#   on every unit after the Ink is placed elsewhere, no move is offered
	fail_test("not implemented: step 2.3")


# Card: Summoning Ink, "**Ink** any 1 **Artist or Summon**. Summon a
# **Sealbrush Spirit** adjacent to an **Inked Sealbrush Spirit** OR adjacent to
# me."
func test_summoning_ink_summons_next_to_an_inked_spirit_or_her() -> void:
	# Given an Inked Spirit far from the Calligrapher
	# When Summoning Ink Inks the opponent and summons next to that Spirit
	# Then a new Spirit stands next to the Inked one
	# And zones next to an un-Inked Spirit, and not next to her, aren't offered
	fail_test("not implemented: step 2.3")
