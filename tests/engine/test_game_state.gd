extends GutTest

## Requirements for game state as plain, serializable data (step 1.1).


# Requirement: a state restored from its own to_dict() is identical, including
# units, tokens, hands, decks, the chain, the Masterpiece zone and the generator.
func test_state_round_trips_through_to_dict() -> void:
	# Given a mid-game state built in this test: two Artists and a summon on the
	#   board, Ink on a unit, two Scales in a zone, cards in hands and decks, a
	#   chain slot with a target zone, a Masterpiece card placed, the generator
	#   advanced, and an open resolution with two recorded answers
	# When it is restored from its own to_dict()
	# Then the restored state's fingerprint equals the original's
	fail_test("not implemented: step 1.1")


# Requirement: every field of every state class is saved; a field added later
# but forgotten in to_dict() is caught here, not as a silent desync.
func test_every_script_variable_appears_in_to_dict() -> void:
	# Given each state class (GameState, PlayerState, Unit, Board, Chain,
	#   ChainSlot, MasterpieceZone, ResolutionRecord, EffectReference,
	#   SeededRandomNumberGenerator, PendingChoice, ChoiceOption)
	# When its script variables (get_property_list, script variables only) are
	#   compared with the keys of its to_dict()
	# Then every variable appears as a key, except an explicit, commented
	#   exclusion list (empty today)
	fail_test("not implemented: step 1.1")


# Requirement: equal states produce identical bytes regardless of the order in
# which they were built (var_to_bytes keeps dictionary insertion order).
func test_fingerprint_ignores_construction_order() -> void:
	# Given two states with the same units, added in opposite orders, and the
	#   same zone tokens, added in opposite orders
	# When both are fingerprinted
	# Then the fingerprints are equal
	fail_test("not implemented: step 1.1")


# Requirement: a different state has a different fingerprint (sensitivity control).
func test_fingerprint_changes_when_state_changes() -> void:
	# Given a state and a copy of it
	# When one unit in the copy is exhausted
	# Then the two fingerprints differ
	fail_test("not implemented: step 1.1")


# Requirement: state holds no floats, which can differ across platforms.
func test_serialized_state_contains_no_floats() -> void:
	# Given the mid-game state from the round-trip test
	# When every value in its to_dict() is visited recursively
	# Then none is of type float
	fail_test("not implemented: step 1.1")


# Requirement: copy() is deep: changing the copy never changes the original.
func test_copy_is_independent_of_the_original() -> void:
	# Given a state and its copy()
	# When the copy's units, hand and chain are changed
	# Then the original's fingerprint is unchanged
	fail_test("not implemented: step 1.1")
