extends GutTest

## Requirements for loading the real card data (step 2.1). These are card-data
## tests: they live in tests/cards/, never in tests/engine/ (vetting rule V15).

const ARTIST_FOLDERS: Array[StringName] = [&"calligrapher", &"dancer"]
const DOCUMENTS: Dictionary[StringName, String] = {&"calligrapher": "Calligrapher.md", &"dancer": "Dancer.md"}
const EXPECTED_ROWS: Dictionary[StringName, int] = {&"calligrapher": 11, &"dancer": 9}

var _transcript: CardTranscript = CardTranscript.new()


# Requirement: both Artists and every one of their cards load from data/.
func test_every_artist_and_card_loads() -> void:
	# Given a ResourceCardCatalog for "calligrapher" and "dancer"
	# When it is created
	var catalog: ResourceCardCatalog = ResourceCardCatalog.new(ARTIST_FOLDERS)

	# Then nothing went wrong loading
	assert_eq(catalog.load_problems(), [] as Array[String], "Every card file should load cleanly.")
	# And both Artists load, with every card their deck and Ability lists name
	for artist_id: StringName in ARTIST_FOLDERS:
		var artist_definition: ArtistDefinition = catalog.artist(artist_id)
		var listed: Array[StringName] = artist_definition.deck_card_ids.duplicate()
		listed.append_array(artist_definition.ability_card_ids)
		listed.append(artist_definition.ascended_ability_card_id)
		for card_id: StringName in listed:
			assert_true(catalog.card_ids().has(card_id), "%s should load card %s." % [artist_id, card_id])
	assert_eq(catalog.card_ids().size(), 11 + 9, "The two Artists should load 20 cards in all.")
	# And the validator finds no problems in either
	assert_eq(ReactCatalogValidator.new().problems_in(catalog, ARTIST_FOLDERS), [] as Array[String],
			"The real card data should pass every validator rule.")


# Requirement: every card's printed text equals the transcript exactly, and no
# card is in only one of the two (vetting rule V6).
func test_printed_text_equals_the_transcript() -> void:
	# Given the Calligrapher's and the Dancer's transcripts and card data
	var catalog: ResourceCardCatalog = ResourceCardCatalog.new(ARTIST_FOLDERS)
	for artist_id: StringName in ARTIST_FOLDERS:
		var transcript_rows: Array[Dictionary] = _transcript.rows_of(DOCUMENTS[artist_id])
		var data_rows: Array[Dictionary] = _transcript.rows_from_catalog(catalog, artist_id)

		# When each card's name, kind, copies and every effect box (type, label,
		#   printed cost, printed text) is compared, runs of spaces collapsed
		# Then every pair is equal
		assert_eq(_transcript.differences(transcript_rows, data_rows), [] as Array[String],
				"%s's card data should match its transcript exactly." % artist_id)
		# And the number of cards compared equals the transcript's row count:
		#   Calligrapher 11 (4 Action, 6 Ability, the Ascended side), Dancer 9
		#   (4 Action, 4 Ability, the Ascended side)
		assert_eq(transcript_rows.size(), EXPECTED_ROWS[artist_id], "%s's transcript should have %d card rows." % [artist_id, EXPECTED_ROWS[artist_id]])
		assert_eq(data_rows.size(), EXPECTED_ROWS[artist_id], "%s's card data should have %d cards." % [artist_id, EXPECTED_ROWS[artist_id]])


# Requirement: a card missing from either side fails the comparison.
func test_a_card_on_only_one_side_fails_the_comparison() -> void:
	# Given the Calligrapher's transcript rows with one row taken out
	var catalog: ResourceCardCatalog = ResourceCardCatalog.new(ARTIST_FOLDERS)
	var transcript_rows: Array[Dictionary] = _transcript.rows_of("Calligrapher.md")
	var data_rows: Array[Dictionary] = _transcript.rows_from_catalog(catalog, &"calligrapher")
	var short_transcript: Array[Dictionary] = transcript_rows.duplicate(true)
	var taken_out: Dictionary = short_transcript.pop_front()

	# When they are compared with the card data
	var missing_from_transcript: Array[String] = _transcript.differences(short_transcript, data_rows)

	# Then the comparison reports that card as missing from the transcript
	assert_eq(missing_from_transcript.size(), 1, "Exactly one difference should be reported.")
	assert_true(missing_from_transcript[0].begins_with("In the card data but not the transcript") and missing_from_transcript[0].contains(taken_out["name"]),
			"The card taken out of the transcript should be named as missing from it.")
	# And given the card data with one card taken out instead
	var short_data: Array[Dictionary] = data_rows.duplicate(true)
	var data_taken_out: Dictionary = short_data.pop_back()
	var missing_from_data: Array[String] = _transcript.differences(transcript_rows, short_data)
	# Then the comparison reports that card as missing from the data
	assert_eq(missing_from_data.size(), 1, "Exactly one difference should be reported.")
	assert_true(missing_from_data[0].begins_with("In the transcript but not the card data") and missing_from_data[0].contains(data_taken_out["name"]),
			"The card taken out of the data should be named as missing from it.")
