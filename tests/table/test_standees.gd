extends GutTest

## Requirements for the characters as standees (step 4.3).


# Requirement: every unit an implemented Artist can put on the board has
# standee art, front and back (vetting rule V24).
func test_every_unit_has_standee_art() -> void:
	# Given the Calligrapher's and the Dancer's visuals and card data
	# When each Artist's own unit and every Summon in their summon pool is
	#   looked up in their standees
	# Then each has a front and a back texture
	# And no standee is listed for a unit the Artist doesn't have
	fail_test("not implemented: step 4.3")


# Requirement: each unit stands as its own standee, in its owner's colour.
func test_each_unit_stands_as_its_own_standee() -> void:
	# Given the standee factory over the real visuals
	# When it makes the Calligrapher's Artist and her blue Sealbrush Spirit
	# Then each shows its own front art
	# And the two show different art
	fail_test("not implemented: step 4.3")


# Requirement: a jump hops and a teleport blinks; a plain move slides.
func test_jumps_hop_teleports_blink_and_moves_slide() -> void:
	# Given the engine's move events: a one-zone move, a jump into the very
	#   next empty zone, and a teleport (each carries "jumped" or "teleported"
	#   only when it is one)
	# When each is presented to a standee
	# Then the move slides, the jump hops (even with no zone skipped) and the
	#   teleport blinks
	fail_test("not implemented: step 4.3")


# Requirement: an exhausted unit leans; a refreshed one stands up again.
func test_an_exhausted_unit_leans_and_a_refreshed_one_straightens() -> void:
	# Given a standee in the tree
	# When it is shown exhausted, then refreshed
	# Then it leans, then stands upright
	# And showing it refreshed again takes no time
	fail_test("not implemented: step 4.3")


# Requirement: a removed unit vanishes and leaves the board.
func test_a_removed_unit_vanishes_and_leaves_the_board() -> void:
	# Given the test table in a scripted match where a Summon is removed
	# When those events are presented until idle
	# Then no character stands in the Summon's old zone
	# And the Artists are still standing
	fail_test("not implemented: step 4.3")


# Requirement: the presenter reaches characters and effects only through
# their interfaces; game code never names a concrete presentation, effect
# scene or model (vetting rule V24).
func test_presentations_are_reached_only_through_their_interfaces() -> void:
	# Given every script under table/ except the composition root and the
	#   classes that are those presentations or their factories
	# When each is searched (comments left out) for StandeePresentation,
	#   SceneVisualEffectPlayer, a ".tscn" path, or a model scene
	# Then nothing is found, and each finding names the file and line
	fail_test("not implemented: step 4.3")
