extends GutTest

## Requirements for showing plays and whose turn it is to answer (step 4.5;
## the user, 2026-12-06: "the other player should be able to see what card was
## played up on the shared screen", and a sign on the shared screen "that they
## need to check their device/controller").

var _catalog: CardCatalog = ResourceCardCatalog.new(TableSceneForTests.ARTISTS)


func _new_table() -> TableSceneForTests:
	# Plain-English implementation:
	# 1. Add the real test table to the tree (freed after the test) and
	#    return it.
	var table: TableSceneForTests = TableSceneForTests.new()
	add_child_autofree(table)
	return table


func _drain(table: TableSceneForTests) -> void:
	# Plain-English implementation:
	# 1. Advance the presenter a frame at a time until it is idle (or a
	#    generous limit passes).
	var frames: int = 0
	while not table.presenter.is_idle() and frames < ScriptedTableMatch.MOST_FRAMES_PER_ANSWER:
		table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
		frames += 1


# Requirement: every card played is shown big on the shared screen.
func test_a_played_card_is_shown_big() -> void:
	# Given the test table in a scripted match
	var table: TableSceneForTests = _new_table()
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	table.presenter.show_view(game.first_view())
	var played: GameEvent = null
	var events: Array[GameEvent] = []
	while played == null and game.answer_once():
		events = game.take_events()
		for event: GameEvent in events:
			if played == null and event.kind == GameEvent.Kind.CARD_PLAYED_TO_CHAIN:
				played = event
		if played == null:
			table.presenter.show_view(game.view())
	assert_not_null(played, "The scripted match should play a card.")
	# When the events of the first card played to the chain are presented
	table.presenter.present(events, game.view())
	table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
	# Then the announcement shows that card's face with "Player N plays" and
	#   its chain slot
	var player: int = played.public_details["player"]
	var artist_id: StringName = game.view().visible_state["players"][player]["artist_id"]
	var face: Texture2D = table.visuals.artist_visuals(artist_id).card_faces[played.public_details["card_id"]]
	assert_eq(table.announcements.card_shown(), face, "The played card's face should be shown.")
	assert_string_contains(table.announcements.text_shown(), "Player %d plays" % [player + 1], "The screen should say who played it.")
	assert_string_contains(table.announcements.text_shown(), "chain slot %d" % played.public_details["slot_index"], "The screen should say which chain slot it goes to.")
	# And the card lies in that chain slot, and leaves the middle of the screen
	#   once its time is up
	assert_eq(table.card_rows.chain_cards_shown().get(played.public_details["slot_index"], -1), player, "The card should lie in its chain slot.")
	_drain(table)
	assert_null(table.announcements.card_shown(), "The big card should leave once its time is up.")


# Requirement: a face-down play shows only the card back (ruling R6).
# No implemented Artist plays face down yet (the Fortune Teller will), so the
# event is built here, as the table would see it; that Artist's pull request
# must make the engine keep the card id out of the public event and test it
# through GameEvent.as_seen_by(GameView.TABLE).
func test_a_face_down_play_shows_only_the_card_back() -> void:
	# Given the test table
	var table: TableSceneForTests = _new_table()
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	table.presenter.show_view(game.first_view())
	# When a CARD_PLAYED_TO_CHAIN event as the table sees a face-down play
	#   (its card id blanked) is presented
	var face_down: GameEvent = GameEvent.new()
	face_down.kind = GameEvent.Kind.CARD_PLAYED_TO_CHAIN
	face_down.public_details = {"player": 1, "slot_index": 1, "card_id": &"", "effect_index": -1, "unit_id": -1}
	face_down.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	table.presenter.present([face_down], game.first_view())
	table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
	# Then the announcement shows the card back
	var dancer: ArtistVisuals = table.visuals.artist_visuals(&"dancer")
	assert_eq(table.announcements.card_shown(), dancer.card_back, "A face-down play should show only the card back.")
	# And no card's face is shown
	assert_false(dancer.card_faces.values().has(table.announcements.card_shown()), "No card's face should be shown for a face-down play.")


# Requirement: while a player has a question to answer, the table shows
# "Player N, check your controller", and never the question's options.
func test_a_pending_question_shows_the_banner_and_no_options() -> void:
	# Given the test table in a scripted match where player 1 is asked to react
	#   to a card
	var table: TableSceneForTests = _new_table()
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	table.presenter.show_view(game.first_view())
	var asked_to_react: bool = false
	while not asked_to_react and game.answer_once():
		var events: Array[GameEvent] = game.take_events()
		var state: GameState = game.table.session.current().state
		asked_to_react = events.any(func(event: GameEvent) -> bool: return event.kind == GameEvent.Kind.CARD_PLAYED_TO_CHAIN) \
				and state.pending_choice != null and state.pending_choice.answering_player == 1
		# When that view is presented
		table.presenter.present(events, game.view())
		_drain(table)
	assert_true(asked_to_react, "The scripted match should ask player 2 to react.")
	# Then the banner names player 2 (player index 1)
	assert_eq(table.announcements.banner_player(), 1, "The banner should name the player who must answer.")
	assert_string_contains(table.announcements.text_shown(), "Player 2, check your controller", "The banner should send player 2 to their controller.")
	# And no text on the screen contains any option's description or the prompt
	var question: PendingChoice = game.table.session.current().state.pending_choice
	for option: ChoiceOption in question.options:
		assert_false(option.description != "" and table.announcements.text_shown().contains(option.description), "The option '%s' should never be on the TV." % option.description)
	assert_false(table.announcements.text_shown().contains(question.prompt), "The question itself should never be on the TV.")


# Requirement: the banner clears once the question is answered, and follows
# the next question to its player.
func test_the_banner_follows_the_questions() -> void:
	# Given a scripted match presented answer by answer
	var table: TableSceneForTests = _new_table()
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	table.presenter.show_view(game.first_view())
	# When each answer's events are presented
	var players_named: Dictionary[int, bool] = {}
	var always_right: bool = true
	while game.answer_once():
		table.presenter.present(game.take_events(), game.view())
		# Then while the events play, the banner is cleared (the question was
		#   answered)
		always_right = always_right and table.announcements.banner_player() == TableAnnouncements.NO_BANNER
		_drain(table)
		# And once they have played, it names whoever must answer next
		var pending: Variant = game.view().visible_state["pending_choice"]
		var expected: int = TableAnnouncements.NO_BANNER if pending == null else pending["answering_player"]
		always_right = always_right and table.announcements.banner_player() == expected
		players_named[table.announcements.banner_player()] = true
	assert_true(always_right, "The banner should clear on each answer and then name the next player to answer.")
	assert_true(players_named.has(0) and players_named.has(1), "Both players should be sent to their controllers during a match.")
	# And when the match ends the banner is cleared
	assert_eq(table.announcements.banner_player(), TableAnnouncements.NO_BANNER, "No one should be asked to check their controller after the match.")


# Requirement: every card of an implemented Artist has a face to show.
func test_every_card_has_a_face() -> void:
	# Given the card catalog and the visuals for the Calligrapher and the Dancer
	var visuals: VisualsCatalog = ResourceVisualsCatalog.new(TableSceneForTests.ARTISTS)
	# When each of their cards is looked up in its Artist's card faces
	var missing: Array[String] = []
	for card_id: StringName in _catalog.card_ids():
		var artist_id: StringName = StringName(String(card_id).get_slice(".", 0))
		if not visuals.artist_visuals(artist_id).card_faces.has(card_id):
			missing.append(String(card_id))
	# Then each has a face, and the missing ones are listed by id
	assert_eq(missing, [] as Array[String], "Every card should have a face.")
	# And each Artist has a card back and three Masterpiece faces
	for artist_id: StringName in TableSceneForTests.ARTISTS:
		assert_not_null(visuals.artist_visuals(artist_id).card_back, "%s should have a card back." % artist_id)
		assert_eq(visuals.artist_visuals(artist_id).masterpiece_faces.keys(), [0, 1, 2], "%s should have a face for each Masterpiece card." % artist_id)
