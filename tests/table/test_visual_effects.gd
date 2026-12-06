extends GutTest

## Requirements for the visual effects (step 4.4; "Full effects this
## campaign").


# Requirement: every card effect of every implemented Artist has its own
# visual effect (vetting rule V24).
func test_every_card_effect_has_its_own_visual_effect() -> void:
	# Given the card catalog and the visuals for the Calligrapher and the Dancer
	# When every effect box of every card of theirs is looked up in the effect
	#   player
	# Then each has a visual effect, and the missing ones are listed by name
	# And an effect box that doesn't exist (index 9 of a card) has none
	fail_test("not implemented: step 4.4")


# Requirement: every effect scene, card or general, plays and finishes.
func test_every_effect_scene_plays_and_finishes() -> void:
	# Given the effect player in the tree
	# When each card effect and each general effect is played at a zone
	# Then each reports a duration above zero
	# And once that time has passed no effect node is left in the tree
	fail_test("not implemented: step 4.4")


# Requirement: a resolved card plays its own effect where it lands.
func test_a_resolved_card_plays_its_own_effect() -> void:
	# Given the test table in a scripted match
	# When the events up to the first CHAIN_SLOT_RESOLVING are presented
	# Then that slot's card effect ("card_id/effect_index") starts before any
	#   of the moves or hits it causes are shown
	# And no other card's effect was started for it
	fail_test("not implemented: step 4.4")


# Requirement: hits, Blocks, summons, removals, Masterpieces, Ascension and
# Descent show their general effects.
func test_general_events_show_their_general_effects() -> void:
	# Given the test table and the three golden seeds' scripted matches, each
	#   played to its end
	# When the events presented are compared with the effects started
	# Then each ARTIST_DAMAGED started DAMAGE_HIT, each HIT_PREVENTED
	#   BLOCK_SHATTER, each HIT_ON_EMPTY_ZONE its effect, each UNIT_SUMMONED
	#   SUMMON_APPEAR, each UNIT_REMOVED SUMMON_VANISH, each ARTIST_ASCENDED
	#   MASTERPIECE_COMPLETED then ASCEND, each ARTIST_DESCENDED DESCEND, in
	#   the same order
	# And across the three matches each of those event kinds happened at least
	#   once, so no check passes for want of an example
	fail_test("not implemented: step 4.4")
