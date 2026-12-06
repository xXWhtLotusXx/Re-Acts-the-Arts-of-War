extends GutTest

## Requirements for loading the real card data (step 2.1). These are card-data
## tests: they live in tests/cards/, never in tests/engine/ (vetting rule V15).


# Requirement: both Artists and every one of their cards load from data/.
func test_every_artist_and_card_loads() -> void:
	# Given a ResourceCardCatalog for "calligrapher" and "dancer"
	# When it is created
	# Then both Artists load, with every card their deck and Ability lists name
	# And the validator finds no problems in either
	fail_test("not implemented: step 2.1")


# Requirement: every card's printed text equals the transcript exactly, and no
# card is in only one of the two (vetting rule V6).
func test_printed_text_equals_the_transcript() -> void:
	# Given the Calligrapher's and the Dancer's transcripts and card data
	# When each card's name, kind, copies and every effect box (type, label,
	# printed cost, printed text) is compared, runs of spaces collapsed
	# Then every pair is equal
	# And the number of cards compared equals the transcript's row count for
	#   each Artist: Calligrapher 11 (4 Action, 6 Ability, the Ascended side),
	#   Dancer 9 (4 Action, 4 Ability, the Ascended side)
	fail_test("not implemented: step 2.1")


# Requirement: a card missing from either side fails the comparison.
func test_a_card_on_only_one_side_fails_the_comparison() -> void:
	# Given the Calligrapher's transcript rows with one row taken out
	# When they are compared with the card data
	# Then the comparison reports that card as missing from the transcript
	# And given the card data with one card taken out instead
	# Then the comparison reports that card as missing from the data
	fail_test("not implemented: step 2.1")
