extends GutTest

## Requirements for the card catalog validator (step 2.1, vetting rule V14).
## Each rule is shown failing on a small catalog built in the test, and the
## real card data is shown passing in test_card_catalog.gd.

var _validator: CatalogValidator = ReactCatalogValidator.new()
var _examples: StateExamples = StateExamples.new()


# Requirement: a sound catalog has no problems.
func test_a_sound_catalog_has_no_problems() -> void:
	# Given an inline catalog with one Artist: a 30-card deck of two cards (20
	#   and 10 copies), its Artist Ability card with an Ascended side, one summon
	#   with its Ability card, and a token pool
	var catalog: InlineCardCatalog = _sound_catalog(&"painter_like", &"ink_like")
	# When it is validated
	# Then there are no problems
	assert_eq(_problems(catalog, [&"painter_like"]), [] as Array[String], "A sound catalog should have no problems.")


# Requirement: a deck card with no copies, or a deck that doesn't add up to 30,
# is rejected (a Resource default never stands in for a printed value).
func test_deck_copies_must_be_set_and_add_up_to_thirty() -> void:
	# Given the sound catalog with one deck card's copies left at 0
	var catalog: InlineCardCatalog = _sound_catalog(&"artist_one", &"token_one")
	catalog.card(&"artist_one.big_card").copies = 0
	# Then the problems name that card's copies
	assert_true(_mentions(_problems(catalog, [&"artist_one"]), "Deck card artist_one.big_card of artist_one has no copies set"), "A deck card with 0 copies should be named.")
	# And given instead copies of 20 and 9
	catalog.card(&"artist_one.big_card").copies = 20
	catalog.card(&"artist_one.small_card").copies = 9
	# Then the problems say the deck has 29 cards, not 30
	assert_true(_mentions(_problems(catalog, [&"artist_one"]), "has 29 cards, not 30"), "A 29-card deck should be reported.")


# Requirement: every effect box has printed text, and the right behaviour.
func test_effect_boxes_need_text_and_the_right_behaviour() -> void:
	# Given the sound catalog with an Intention box whose printed text is empty
	var catalog: InlineCardCatalog = _sound_catalog(&"artist_one", &"token_one")
	var box: EffectDefinition = catalog.card(&"artist_one.big_card").effects[0]
	box.printed_text = "  "
	# Then the problems name that card's empty text
	assert_true(_mentions(_problems(catalog, [&"artist_one"]), "artist_one.big_card effect 0 has no printed text"), "Empty printed text should be named.")
	# And given an Intention box with no behaviour
	box.printed_text = "Do something."
	box.behaviour = null
	# Then the problems name the missing behaviour
	assert_true(_mentions(_problems(catalog, [&"artist_one"]), "artist_one.big_card effect 0 has no behaviour"), "A missing behaviour should be named.")
	# And given a PASSIVE box that has a behaviour
	box.behaviour = DoNothingEffect.new()
	box.type = EffectDefinition.Type.PASSIVE
	# Then the problems say a printed passive's behaviour belongs to the Artist's
	#   passive triggers
	assert_true(_mentions(_problems(catalog, [&"artist_one"]), "belongs to the Artist's passive triggers"), "A printed passive with a behaviour should be reported.")


# Requirement: Ability cards hang together: the Normal side is one of the
# Artist's Ability cards, and every summon has exactly one Ability card.
func test_ability_cards_and_summons_hang_together() -> void:
	# Given the sound catalog whose artist_ability_card_id names a card not in
	#   ability_card_ids
	var catalog: InlineCardCatalog = _sound_catalog(&"artist_one", &"token_one")
	var artist_definition: ArtistDefinition = catalog.artist(&"artist_one")
	artist_definition.artist_ability_card_id = &"artist_one.big_card"
	# Then the problems name the Normal side
	assert_true(_mentions(_problems(catalog, [&"artist_one"]), "Normal side artist_one.big_card"), "A Normal side outside the Ability cards should be named.")
	# And given a summon in the pool with no Ability card naming it
	artist_definition.artist_ability_card_id = &"artist_one.the_artist"
	artist_definition.summon_pool[&"artist_one.second_summon"] = 1
	# Then the problems name that summon
	assert_true(_mentions(_problems(catalog, [&"artist_one"]), "Summon artist_one.second_summon of artist_one has 0 Ability cards"), "A summon with no Ability card should be named.")
	# And given an Ability card naming a unit that is neither the Artist nor a
	#   summon in its pool
	artist_definition.summon_pool.erase(&"artist_one.second_summon")
	catalog.card(&"artist_one.summon_card").unit_definition_id = &"artist_one.stranger"
	# Then the problems name that card's unit
	assert_true(_mentions(_problems(catalog, [&"artist_one"]), "names unit artist_one.stranger"), "An Ability card naming an unknown unit should be named.")


# Requirement: a token name belongs to one Artist (the effect context finds a
# token's owner by its name; carried from step 1.4).
func test_a_token_name_used_by_two_artists_is_rejected() -> void:
	# Given two Artists whose token pools both contain "ink"
	var catalog: InlineCardCatalog = _sound_catalog(&"artist_one", &"ink")
	_add_sound_artist(catalog, &"artist_two", &"ink")
	# When they are validated together
	var problems: Array[String] = _problems(catalog, [&"artist_one", &"artist_two"])
	# Then the problems name "ink" and both Artists
	assert_true(_mentions(problems, "Token ink is in the pools of both artist_one and artist_two"), "A token shared by two Artists should be named.")


# Requirement: an Artist needs a setup behaviour, and card ids are unique.
func test_setup_behaviour_and_unique_card_ids() -> void:
	# Given the sound catalog with its setup behaviour left empty
	var catalog: InlineCardCatalog = _sound_catalog(&"artist_one", &"token_one")
	catalog.artist(&"artist_one").setup_behaviour = null
	# Then the problems name the missing setup
	assert_true(_mentions(_problems(catalog, [&"artist_one"]), "artist_one has no setup behaviour"), "A missing setup behaviour should be named.")
	# And given two Artists that both list a card with the same id
	catalog.artist(&"artist_one").setup_behaviour = DoNothingEffect.new()
	_add_sound_artist(catalog, &"artist_two", &"token_two")
	catalog.artist(&"artist_two").deck_card_ids.assign([&"artist_one.big_card", &"artist_two.small_card"])
	# Then the problems name that id
	assert_true(_mentions(_problems(catalog, [&"artist_one", &"artist_two"]), "Card id artist_one.big_card is used by both artist_one and artist_two"),
			"A card id listed by two Artists should be named.")


# Requirement: an Artist or card id missing from the catalog is reported as a
# problem, and validation goes on to report every other problem instead of
# stopping at the first missing id.
func test_a_missing_id_is_reported_and_the_rest_still_checked() -> void:
	# Given the sound catalog whose deck, Ability cards and Ascended side each
	#   list a card id the catalog doesn't have
	var catalog: InlineCardCatalog = _sound_catalog(&"artist_one", &"token_one")
	var artist_definition: ArtistDefinition = catalog.artist(&"artist_one")
	artist_definition.deck_card_ids.append(&"artist_one.missing_deck_card")
	artist_definition.ability_card_ids.append(&"artist_one.missing_ability_card")
	artist_definition.ascended_ability_card_id = &"artist_one.missing_ascended_side"
	# And its setup behaviour left empty, a problem found after the deck checks
	artist_definition.setup_behaviour = null
	# When it is validated together with an Artist id the catalog doesn't have
	var problems: Array[String] = _problems(catalog, [&"artist_one", &"missing_artist"])
	# Then each missing card is named once
	for missing_id: String in ["artist_one.missing_deck_card", "artist_one.missing_ability_card", "artist_one.missing_ascended_side"]:
		var naming: Array[String] = problems.filter(func(problem: String) -> bool: return problem.contains(missing_id))
		assert_eq(naming, ["Artist artist_one lists card %s, which is not in the catalog." % missing_id] as Array[String],
				"A missing card should be reported once, as not in the catalog.")
	# And the missing Artist is named
	assert_true(_mentions(problems, "There is no Artist missing_artist in the catalog."), "A missing Artist should be reported.")
	# And the other problems are still reported
	assert_true(_mentions(problems, "artist_one has no setup behaviour"), "Validation should go on past missing ids.")
	# But a card that is in the catalog is not reported as missing
	assert_false(_mentions(problems, "artist_one.big_card, which is not in the catalog"), "A card in the catalog should not be reported missing.")


# --- Helpers ---

func _sound_catalog(artist_id: StringName, token: StringName) -> InlineCardCatalog:
	# Plain-English implementation:
	# 1. Make an empty inline catalog.
	# 2. Add a sound Artist with the given id and token, and return
	#    the catalog.
	var catalog: InlineCardCatalog = InlineCardCatalog.new()
	_add_sound_artist(catalog, artist_id, token)
	return catalog


## Adds an Artist with a 30-card deck (20 + 10), its Artist Ability card and
## Ascended side, one summon with its Ability card, and one token.
func _add_sound_artist(catalog: InlineCardCatalog, artist_id: StringName, token: StringName) -> void:
	# Plain-English implementation:
	# 1. Add the deck cards (20 and 10 copies), the Artist Ability card and its Ascended side,
	#    and the summon's Ability card, all prefixed with the Artist id.
	# 2. Build the Artist: deck, Ability cards, Normal and Ascended sides, 2 summons in the pool,
	#    10 of the token, and a setup that does nothing.
	# 3. Add the Artist to the catalog.
	var prefix: String = String(artist_id) + "."
	catalog.add_card(_card(prefix + "big_card", CardDefinition.Kind.ACTION, 20, &""))
	catalog.add_card(_card(prefix + "small_card", CardDefinition.Kind.ACTION, 10, &""))
	catalog.add_card(_card(prefix + "the_artist", CardDefinition.Kind.ABILITY, 0, artist_id))
	catalog.add_card(_card(prefix + "the_artist_ascended", CardDefinition.Kind.ABILITY, 0, artist_id))
	catalog.add_card(_card(prefix + "summon_card", CardDefinition.Kind.ABILITY, 0, StringName(prefix + "summon")))
	var artist_definition: ArtistDefinition = ArtistDefinition.new()
	artist_definition.id = artist_id
	artist_definition.name = String(artist_id)
	artist_definition.has_deck = true
	artist_definition.deck_card_ids.assign([StringName(prefix + "big_card"), StringName(prefix + "small_card")])
	artist_definition.ability_card_ids.assign([StringName(prefix + "the_artist"), StringName(prefix + "summon_card")])
	artist_definition.artist_ability_card_id = StringName(prefix + "the_artist")
	artist_definition.ascended_ability_card_id = StringName(prefix + "the_artist_ascended")
	artist_definition.summon_pool[StringName(prefix + "summon")] = 2
	artist_definition.token_pool[token] = 10
	artist_definition.setup_behaviour = DoNothingEffect.new()
	catalog.add_artist(artist_definition)


func _card(card_id: String, kind: CardDefinition.Kind, copies: int, unit_definition_id: StringName) -> CardDefinition:
	# Plain-English implementation:
	# 1. Make a card with a do-nothing behaviour.
	# 2. Set its kind, copies and unit, and give its effect printed text.
	# 3. Return the card.
	var definition: CardDefinition = _examples.card_with_effect(StringName(card_id), DoNothingEffect.new())
	definition.kind = kind
	definition.copies = copies
	definition.unit_definition_id = unit_definition_id
	definition.effects[0].printed_text = "Do something."
	return definition


func _problems(catalog: CardCatalog, artist_ids: Array) -> Array[String]:
	# Plain-English implementation:
	# 1. Copy the Artist ids into a typed array.
	# 2. Return the validator's problems for those Artists.
	var typed_ids: Array[StringName] = []
	typed_ids.assign(artist_ids)
	return _validator.problems_in(catalog, typed_ids)


func _mentions(problems: Array[String], text: String) -> bool:
	# Plain-English implementation:
	# 1. Return true as soon as one problem contains the text.
	# 2. Otherwise print every problem found, to help the reader, and return false.
	for problem: String in problems:
		if problem.contains(text):
			return true
	gut.p("Problems found: %s" % [problems])
	return false
