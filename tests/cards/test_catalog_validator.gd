extends GutTest

## Requirements for the card catalog validator (step 2.1, vetting rule V14).
## Each rule is shown failing on a small catalog built in the test, and the
## real card data is shown passing in test_card_catalog.gd.


# Requirement: a sound catalog has no problems.
func test_a_sound_catalog_has_no_problems() -> void:
	# Given an inline catalog with one Artist: a 30-card deck of two cards (20
	#   and 10 copies), its Artist Ability card with an Ascended side, one summon
	#   with its Ability card, and a token pool
	# When it is validated
	# Then there are no problems
	fail_test("not implemented: step 2.1")


# Requirement: a deck card with no copies, or a deck that doesn't add up to 30,
# is rejected (a Resource default never stands in for a printed value).
func test_deck_copies_must_be_set_and_add_up_to_thirty() -> void:
	# Given the sound catalog with one deck card's copies left at 0
	# Then the problems name that card's copies
	# And given instead copies of 20 and 9
	# Then the problems say the deck has 29 cards, not 30
	fail_test("not implemented: step 2.1")


# Requirement: every effect box has printed text, and the right behaviour.
func test_effect_boxes_need_text_and_the_right_behaviour() -> void:
	# Given the sound catalog with an Intention box whose printed text is empty
	# Then the problems name that card's empty text
	# And given an Intention box with no behaviour
	# Then the problems name the missing behaviour
	# And given a PASSIVE box that has a behaviour
	# Then the problems say a printed passive's behaviour belongs to the Artist's
	#   passive triggers
	fail_test("not implemented: step 2.1")


# Requirement: Ability cards hang together: the Normal side is one of the
# Artist's Ability cards, and every summon has exactly one Ability card.
func test_ability_cards_and_summons_hang_together() -> void:
	# Given the sound catalog whose artist_ability_card_id names a card not in
	#   ability_card_ids
	# Then the problems name the Normal side
	# And given a summon in the pool with no Ability card naming it
	# Then the problems name that summon
	# And given an Ability card naming a unit that is neither the Artist nor a
	#   summon in its pool
	# Then the problems name that card's unit
	fail_test("not implemented: step 2.1")


# Requirement: a token name belongs to one Artist (the effect context finds a
# token's owner by its name; carried from step 1.4).
func test_a_token_name_used_by_two_artists_is_rejected() -> void:
	# Given two Artists whose token pools both contain "ink"
	# When they are validated together
	# Then the problems name "ink" and both Artists
	fail_test("not implemented: step 2.1")


# Requirement: an Artist needs a setup behaviour, and card ids are unique.
func test_setup_behaviour_and_unique_card_ids() -> void:
	# Given the sound catalog with its setup behaviour left empty
	# Then the problems name the missing setup
	# And given two Artists that both list a card with the same id
	# Then the problems name that id
	fail_test("not implemented: step 2.1")
