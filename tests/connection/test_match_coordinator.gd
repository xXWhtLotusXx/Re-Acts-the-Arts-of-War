extends GutTest

## Requirements for the table's MatchCoordinator, with in-memory phones (step
## 3.2). The real cards are used: the Calligrapher and the Dancer.

var _table: TableWithPhones
var _answers: AnswerPolicy = VariedScriptedAnswers.new()


func before_each() -> void:
	# Plain-English implementation:
	# 1. Start each test with a fresh table.
	_table = TableWithPhones.new()


# Requirement: the first phone to join creates the lobby, choosing public or
# private and, for private, a password; the table checks the settings.
func test_the_first_phone_creates_the_lobby() -> void:
	# Given an open table, waiting for a creator, advertised as such
	var token: String = _table.open()
	assert_eq(_table.host.advertised().visibility, LobbyListing.Visibility.WAITING_FOR_CREATOR, "A new table waits for a creator.")
	# When a phone JOINs with the table's session token
	var creator: InMemoryConnection = _table.join()
	# Then it gets JOIN_ACCEPTED (seat 0, creates_lobby true) and the stage is
	#   CREATING
	var accepted: ProtocolMessage = _table.last_of(creator, ProtocolMessage.Kind.JOIN_ACCEPTED)
	assert_eq(accepted.payload["seat"] if accepted != null else -1, 0, "The creator should be seated in seat 0.")
	assert_true(accepted != null and accepted.payload["creates_lobby"], "The first phone should create the lobby.")
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.CREATING, "The table should wait for the lobby's settings.")
	# And a second phone joining now gets JOIN_REJECTED (LOBBY_NOT_READY)
	var early: InMemoryConnection = _table.join()
	assert_eq(_rejection_of(early), ProtocolMessage.JoinRejection.LOBBY_NOT_READY, "No one may join before the lobby exists.")
	# And CREATE_LOBBY with an empty name, a 25-character name, PRIVATE with a
	#   3- or 5-character password (the shortest is 6), PUBLIC with a password,
	#   or a name holding a direction override or a line break each get
	#   LOBBY_SETTINGS_REFUSED with the matching problem
	var bad_settings: Array[Array] = [
		["", LobbyListing.Visibility.PUBLIC, "", ProtocolMessage.LobbySettingsProblem.BAD_NAME],
		["x".repeat(25), LobbyListing.Visibility.PUBLIC, "", ProtocolMessage.LobbySettingsProblem.BAD_NAME],
		["Friday Night", LobbyListing.Visibility.PRIVATE, "abc", ProtocolMessage.LobbySettingsProblem.BAD_PASSWORD],
		["Friday Night", LobbyListing.Visibility.PRIVATE, "12345", ProtocolMessage.LobbySettingsProblem.BAD_PASSWORD],
		["Friday" + String.chr(0x202E) + "Night", LobbyListing.Visibility.PUBLIC, "", ProtocolMessage.LobbySettingsProblem.BAD_NAME],
		["Friday" + String.chr(0x0A) + "Night", LobbyListing.Visibility.PUBLIC, "", ProtocolMessage.LobbySettingsProblem.BAD_NAME],
		["Friday Night", LobbyListing.Visibility.PUBLIC, "open sesame", ProtocolMessage.LobbySettingsProblem.BAD_PASSWORD],
		["Friday Night", LobbyListing.Visibility.WAITING_FOR_CREATOR, "", ProtocolMessage.LobbySettingsProblem.BAD_VISIBILITY],
	]
	for settings: Array in bad_settings:
		_table.send(creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": settings[0], "visibility": settings[1], "password": settings[2]})
		_table.tick()
		var refused: ProtocolMessage = _table.last_of(creator, ProtocolMessage.Kind.LOBBY_SETTINGS_REFUSED)
		assert_eq(refused.payload["problem"] if refused != null else -1, settings[3], "Settings %s should be refused." % [settings])
		_table.forget_messages(creator)
	# And CREATE_LOBBY "Friday Night", PRIVATE, "open sesame" creates the lobby:
	#   the stage is LOBBY, the creator gets LOBBY_UPDATE (name, PRIVATE, no
	#   password in it), and the table advertises "Friday Night", PRIVATE, 1 seat
	#   free
	_create_private_lobby(creator)
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.LOBBY, "The lobby should exist.")
	var update: ProtocolMessage = _table.last_of(creator, ProtocolMessage.Kind.LOBBY_UPDATE)
	assert_not_null(update, "The creator should hear how the lobby stands.")
	if update != null:
		assert_eq(update.payload["lobby_name"], "Friday Night", "The update should name the lobby.")
		assert_eq(update.payload["visibility"], LobbyListing.Visibility.PRIVATE, "The update should say it is private.")
		assert_false(var_to_str(update.payload).contains("open sesame"), "No message carries the password.")
	var listing: LobbyListing = _table.host.advertised()
	assert_eq([listing.session_token, listing.lobby_name, listing.visibility, listing.seats_free], [token, "Friday Night", LobbyListing.Visibility.PRIVATE, 1],
			"The table should advertise the private lobby with one seat free.")


# Requirement: a private lobby needs its password; a public one doesn't; and a
# password can't be guessed by trying many quickly.
func test_joining_a_private_lobby_needs_its_password() -> void:
	# Given the private lobby above
	_table.open()
	_create_private_lobby(_table.join())
	# When a phone JOINs with the password "open sesame?"
	var wrong: InMemoryConnection = _table.join("open sesame?")
	# Then it gets JOIN_REJECTED (WRONG_PASSWORD) and is closed
	assert_eq(_rejection_of(wrong), ProtocolMessage.JoinRejection.WRONG_PASSWORD, "A wrong password should be refused.")
	_table.tick(MatchCoordinator.CLOSE_REFUSED_AFTER_MILLISECONDS)
	assert_true(wrong.is_closed(), "A refused phone should be closed.")
	# And after WRONG_PASSWORDS_ALLOWED wrong passwords in a row, even the right
	#   one gets TOO_MANY_ATTEMPTS until LOCKED_OUT_MILLISECONDS have passed
	for attempt: int in range(MatchCoordinator.WRONG_PASSWORDS_ALLOWED - 1):
		_table.join("guess %d" % attempt)
	assert_eq(_rejection_of(_table.join("open sesame")), ProtocolMessage.JoinRejection.TOO_MANY_ATTEMPTS, "Too many wrong passwords should lock joining.")
	_table.tick(MatchCoordinator.LOCKED_OUT_MILLISECONDS)
	# And then "open sesame" seats it in seat 1 (creates_lobby false)
	var right: InMemoryConnection = _table.join("open sesame")
	var accepted: ProtocolMessage = _table.last_of(right, ProtocolMessage.Kind.JOIN_ACCEPTED)
	assert_not_null(accepted, "The right password should be accepted once the lock-out ends.")
	if accepted != null:
		assert_eq(accepted.payload["seat"], 1, "The second phone should be seat 1.")
		assert_false(accepted.payload["creates_lobby"], "Only the first phone creates the lobby.")
	# And for a public lobby, a JOIN with any password, or none, is seated
	var public_table: TableWithPhones = TableWithPhones.new()
	public_table.open()
	var creator: InMemoryConnection = public_table.join()
	public_table.send(creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Open Table", "visibility": LobbyListing.Visibility.PUBLIC, "password": ""})
	public_table.tick()
	assert_not_null(public_table.last_of(public_table.join("anything"), ProtocolMessage.Kind.JOIN_ACCEPTED), "A public lobby ignores passwords.")


# Requirement: only phones for this table, in this protocol version, while a
# seat is free, are seated.
func test_only_this_tables_phones_in_this_version_are_seated() -> void:
	# Given a lobby with one seat taken
	_table.open()
	var creator: InMemoryConnection = _table.join()
	_table.send(creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Open Table", "visibility": LobbyListing.Visibility.PUBLIC, "password": ""})
	_table.tick()
	# When phones JOIN with another table's session token, and in protocol
	#   version PROTOCOL_VERSION + 1
	var other_session: InMemoryConnection = _table.new_phone()
	_table.send(other_session, ProtocolMessage.Kind.JOIN, {"session_token": "5e55ff", "password": ""})
	var newer: InMemoryConnection = _table.new_phone()
	var newer_join: ProtocolMessage = ProtocolMessage.new(ProtocolMessage.Kind.JOIN, {"session_token": _table.coordinator.ticket().session_token, "password": ""})
	newer_join.protocol_version = ProtocolMessage.PROTOCOL_VERSION + 1
	newer.send(newer_join)
	_table.tick()
	# Then they get JOIN_REJECTED with WRONG_SESSION and VERSION_MISMATCH, and
	#   each connection is closed
	assert_eq(_rejection_of(other_session), ProtocolMessage.JoinRejection.WRONG_SESSION, "Another table's token should be refused.")
	assert_eq(_rejection_of(newer), ProtocolMessage.JoinRejection.VERSION_MISMATCH, "Another protocol version should be refused politely.")
	# And a phone whose first message isn't JOIN or REJOIN, and one that sends
	#   nothing for JOIN_WITHIN_MILLISECONDS, are closed
	var rude: InMemoryConnection = _table.new_phone()
	_table.send(rude, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"dancer"})
	var quiet: InMemoryConnection = _table.new_phone()
	_table.keep_silent(quiet)
	_table.tick(MatchCoordinator.JOIN_WITHIN_MILLISECONDS + 100)
	for closed_phone: InMemoryConnection in [other_session, newer, rude, quiet]:
		assert_true(closed_phone.is_closed(), "A phone that didn't join properly should be closed.")
	# And once both seats are taken, a third proper JOIN gets TABLE_FULL
	_table.join()
	assert_eq(_rejection_of(_table.join()), ProtocolMessage.JoinRejection.TABLE_FULL, "A full table should refuse a third phone.")


# Requirement: hostile bytes or payloads from a phone never crash the table.
func test_hostile_input_closes_the_phone_and_harms_nothing() -> void:
	# Given an open table with one seated phone and a waiting connection
	_table.open()
	var creator: InMemoryConnection = _table.join()
	_table.send(creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Open Table", "visibility": LobbyListing.Visibility.PUBLIC, "password": ""})
	_table.tick()
	var seated: InMemoryConnection = _table.join()
	var waiting: InMemoryConnection = _table.new_phone()
	var nameless: InMemoryConnection = _table.new_phone()
	# When they send bytes that don't decode, a JOIN with no session token, and
	#   an ANSWER whose option_index is a String
	waiting.send_raw(PackedByteArray([1, 2, 3, 4, 5, 6, 7, 8, 9]))
	nameless.send_raw(VariantMessageCodec.new().encode(ProtocolMessage.new(ProtocolMessage.Kind.JOIN, {"password": ""})))
	seated.send_raw(var_to_bytes({"kind": ProtocolMessage.Kind.ANSWER, "protocol_version": ProtocolMessage.PROTOCOL_VERSION, "payload": {"choice_id": 1, "option_index": "0"}}))
	_table.tick()
	# Then each sender is closed (or its message dropped), no script error is
	#   logged, and the other seat is unaffected
	for hostile: InMemoryConnection in [waiting, nameless, seated]:
		assert_true(hostile.is_closed(), "A phone sending something unreadable should be closed.")
	_table.tick()
	var update: ProtocolMessage = _table.last_of(creator, ProtocolMessage.Kind.LOBBY_UPDATE)
	assert_eq(update.payload["seats_present"] if update != null else [], [true, false], "The creator stays seated; the hostile seat is freed.")
	assert_true(creator.is_open(), "The other seat should be unaffected.")


# Requirement: the match starts once both seats are present and have chosen
# different Artists from the catalog.
func test_the_match_starts_when_both_seats_choose_an_artist() -> void:
	# Given a lobby with two seated phones
	_table.open()
	var first: InMemoryConnection = _table.join()
	_table.send(first, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Open Table", "visibility": LobbyListing.Visibility.PUBLIC, "password": ""})
	_table.tick()
	var second: InMemoryConnection = _table.join()
	# When the first chooses the Calligrapher
	_table.send(first, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"calligrapher"})
	_table.tick()
	# Then both get a LOBBY_UPDATE showing it, and no match has started
	for phone: InMemoryConnection in [first, second]:
		var update: ProtocolMessage = _table.last_of(phone, ProtocolMessage.Kind.LOBBY_UPDATE)
		assert_eq(update.payload["artists_chosen"] if update != null else [], [&"calligrapher", &""], "Both phones should see the choice.")
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.LOBBY, "No match yet.")
	# And when the second chooses an Artist not in the catalog, or the
	#   Calligrapher too, it gets ARTIST_REFUSED and stays seated
	for refused_artist: StringName in [&"fortune_teller", &"calligrapher"]:
		_table.forget_messages(second)
		_table.send(second, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": refused_artist})
		_table.tick()
		var refusal: ProtocolMessage = _table.last_of(second, ProtocolMessage.Kind.ARTIST_REFUSED)
		assert_eq(refusal.payload["artist_id"] if refusal != null else &"", refused_artist, "%s should be refused." % refused_artist)
		assert_true(second.is_open(), "A refused choice leaves the phone seated.")
	# And when it chooses the Dancer, the match starts: the stage is PLAYING,
	#   the session's setup pairs the Calligrapher (Player 1) with the Dancer, and
	#   the table advertises no free seat
	_table.send(second, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"dancer"})
	_table.tick()
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.PLAYING, "The match should start.")
	assert_eq([_table.session.setup().player_one_artist_id, _table.session.setup().player_two_artist_id], [&"calligrapher", &"dancer"], "Seat 0's Artist is Player 1's.")
	assert_eq(_table.host.advertised().seats_free, 0, "A table playing a match has no free seat.")


# Requirement: a phone that drops in the lobby gives up its seat; a lobby with
# nobody left in it is gone.
func test_a_lobby_drop_frees_the_seat() -> void:
	# Given a public lobby with two seated phones, the first (the creator) having
	#   chosen the Calligrapher
	_table.open()
	var first: InMemoryConnection = _table.join()
	_table.send(first, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Open Table", "visibility": LobbyListing.Visibility.PUBLIC, "password": ""})
	_table.tick()
	var second: InMemoryConnection = _table.join()
	_table.send(first, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"calligrapher"})
	_table.tick()
	# When the first phone's connection closes (or it goes silent for
	#   SILENCE_LIMIT_MILLISECONDS)
	_table.keep_silent(first)
	_table.tick(ProtocolMessage.SILENCE_LIMIT_MILLISECONDS + 100)
	# Then the second phone gets a LOBBY_UPDATE showing seat 0 free and no
	#   choice, the lobby keeps its name and visibility, and no match starts when
	#   the second chooses
	var update: ProtocolMessage = _table.last_of(second, ProtocolMessage.Kind.LOBBY_UPDATE)
	assert_eq(update.payload["seats_present"] if update != null else [], [false, true], "Seat 0 should be free.")
	assert_eq(update.payload["artists_chosen"] if update != null else [], [&"", &""], "The departed choice should be forgotten.")
	assert_eq(update.payload["lobby_name"] if update != null else "", "Open Table", "The lobby keeps its name.")
	_table.send(second, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"dancer"})
	_table.tick()
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.LOBBY, "No match with one phone.")
	# And a new phone joining is seated in seat 0
	var newcomer: InMemoryConnection = _table.join()
	var accepted: ProtocolMessage = _table.last_of(newcomer, ProtocolMessage.Kind.JOIN_ACCEPTED)
	assert_eq(accepted.payload["seat"] if accepted != null else -1, 0, "The free seat 0 should be taken.")
	# And when both phones have left, the table is WAITING_FOR_CREATOR again and
	#   advertised as such
	second.close()
	newcomer.close()
	_table.tick()
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.WAITING_FOR_CREATOR, "An empty lobby is gone.")
	assert_eq(_table.host.advertised().visibility, LobbyListing.Visibility.WAITING_FOR_CREATOR, "The table waits for a new creator.")
	# And a creator dropping before creating the lobby also puts the table back
	#   to WAITING_FOR_CREATOR
	var hesitant: InMemoryConnection = _table.join()
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.CREATING, "The new creator is creating.")
	hesitant.close()
	_table.tick()
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.WAITING_FOR_CREATOR, "A creator who leaves leaves no lobby.")


# Requirement: after every step each phone gets exactly its own view and its
# events as it may see them, and the table gets the table's.
func test_each_phone_gets_only_its_own_view_and_events() -> void:
	# Given a started match
	var phones: Array[InMemoryConnection] = _table.start_match()
	_table.coordinator.take_table_events()
	# When each step is played by the scripted answers through the phones
	for step: int in range(60):
		if _table.coordinator.stage() != MatchCoordinator.Stage.PLAYING:
			break
		for phone: InMemoryConnection in phones:
			_table.forget_messages(phone)
		var events_before: int = _table.session.current().events.size()
		_table.answer_by(_answers, phones)
		var current: StepResult = _table.session.current()
		# Then after each step Player 1's phone's last VIEW_UPDATE equals
		#   view_for(Player 1), Player 2's equals view_for(Player 2), and the
		#   table_view equals view_for(TABLE)
		for player: int in range(2):
			var update: ProtocolMessage = _table.last_of(phones[player], ProtocolMessage.Kind.VIEW_UPDATE)
			assert_eq(var_to_str(update.payload["view"]) if update != null else "", var_to_str(current.state.view_for(player).visible_state), "Player %d should see exactly their own view." % player)
			# And each phone's EVENT_BATCH holds the step's events as_seen_by its
			#   player
			var expected_events: Array[Dictionary] = []
			for event: GameEvent in current.events:
				expected_events.append(event.as_seen_by(player).to_dict())
			var batch: ProtocolMessage = _table.last_of(phones[player], ProtocolMessage.Kind.EVENT_BATCH)
			var received_events: Array = batch.payload["events"] if batch != null else []
			assert_eq(_each_as_text(received_events), _each_as_text(expected_events), "Player %d should get the step's events as they may see them." % player)
		assert_eq(_table.coordinator.table_view().fingerprint(), current.state.view_for(GameView.TABLE).fingerprint(), "The table should see the table's view.")
		var table_events: Array[Dictionary] = []
		for event: GameEvent in _table.coordinator.take_table_events():
			table_events.append(event.to_dict())
		var expected_table_events: Array[Dictionary] = []
		for event: GameEvent in current.events:
			expected_table_events.append(event.as_seen_by(GameView.TABLE).to_dict())
		assert_eq(_each_as_text(table_events), _each_as_text(expected_table_events), "The table should get the step's events as it may see them.")
		assert_ne(events_before, -1, "Each step was played.")


# Requirement (vetting rule V22): what a phone, and the shared table screen,
# receive depends only on what they may see. Two matches that differ only in
# Player 2's hidden information (hand and deck order) send byte-identical
# streams to Player 1's phone, and identical table views and events.
func test_hidden_information_never_reaches_the_other_phone_or_the_table() -> void:
	# Given two tables, each with two in-memory phones, playing the same match
	#   except that Player 2's hand and deck differ in hidden ways (same sizes,
	#   different cards and order): the second table lists the Dancer's deck
	#   cards in reverse, so the same shuffle deals him different cards
	var real_cards: ResourceCardCatalog = ResourceCardCatalog.new(TableWithPhones.ARTISTS)
	var reversed_cards: InlineCardCatalog = InlineCardCatalog.new()
	for artist_id: StringName in TableWithPhones.ARTISTS:
		var artist: ArtistDefinition = real_cards.artist(artist_id)
		if artist_id == &"dancer":
			artist = artist.duplicate()
			var reversed_deck: Array[StringName] = artist.deck_card_ids.duplicate()
			reversed_deck.reverse()
			artist.deck_card_ids = reversed_deck
		reversed_cards.add_artist(artist)
	for card_id: StringName in real_cards.card_ids():
		reversed_cards.add_card(real_cards.card(card_id))
	var tables: Array[TableWithPhones] = [TableWithPhones.new(real_cards), TableWithPhones.new(reversed_cards)]
	var phones_by_table: Array = [tables[0].start_match(), tables[1].start_match()]
	assert_ne(tables[0].session.current().state.players[1].deck, tables[1].session.current().state.players[1].deck,
			"Player 2's decks should differ, or the test proves nothing.")
	# When both are played for several turns in which Player 2 only passes (so
	#   nothing Player 2 holds is revealed)
	var table_streams: Array[Array] = [[], []]
	var player_one_answers: AnswerPolicy = VariedScriptedAnswers.new()
	for step: int in range(80):
		for table_index: int in range(2):
			var table: TableWithPhones = tables[table_index]
			if table.coordinator.stage() != MatchCoordinator.Stage.PLAYING:
				continue
			var state: GameState = table.session.current().state
			var question: PendingChoice = state.pending_choice
			if question.answering_player == 0:
				table.answer_by(player_one_answers, phones_by_table[table_index])
			else:
				table.send(phones_by_table[table_index][1], ProtocolMessage.Kind.ANSWER, {"choice_id": question.choice_id, "option_index": question.options.size() - 1})
				table.tick()
			table_streams[table_index].append(table.coordinator.table_view().fingerprint())
			for event: GameEvent in table.coordinator.take_table_events():
				table_streams[table_index].append(var_to_str(event.to_dict()))
	# Then the bytes Player 1's phone received are identical in both, and so are
	#   the table views and table events after every step
	assert_eq(phones_by_table[0][0].received_bytes(), phones_by_table[1][0].received_bytes(), "Player 1's phone should receive exactly the same bytes.")
	assert_eq(table_streams[0], table_streams[1], "The table should see exactly the same views and events.")
	# And the bytes Player 2's phone received differ (so the test can see a
	#   difference when there is one)
	assert_ne(phones_by_table[0][1].received_bytes(), phones_by_table[1][1].received_bytes(), "Player 2's own phone should see their different cards.")


# Requirement: a command's player comes from the connection, not the message,
# so a phone can't answer for the other seat.
func test_a_phone_cannot_answer_for_the_other_seat() -> void:
	# Given a started match where Player 1 must answer
	var phones: Array[InMemoryConnection] = _table.start_match()
	_play_until_player_must_answer(phones, 0)
	var before: String = _table.session.current().state.view_for(GameView.TABLE).fingerprint()
	var question: PendingChoice = _table.session.current().state.pending_choice
	_table.forget_messages(phones[0])
	# When Player 2's phone sends an ANSWER for that question
	_table.send(phones[1], ProtocolMessage.Kind.ANSWER, {"choice_id": question.choice_id, "option_index": 0})
	_table.tick()
	# Then Player 2's phone gets ANSWER_REJECTED (WRONG_PLAYER), Player 1's phone
	#   gets nothing new, and the match state is unchanged
	var rejection: ProtocolMessage = _table.last_of(phones[1], ProtocolMessage.Kind.ANSWER_REJECTED)
	assert_eq(rejection.payload["reason"] if rejection != null else -1, StepResult.Rejection.WRONG_PLAYER, "Player 2 can't answer Player 1's question.")
	assert_true(_table.messages(phones[0]).is_empty(), "Player 1 should hear nothing about it.")
	assert_eq(_table.session.current().state.view_for(GameView.TABLE).fingerprint(), before, "Nothing should change.")
	# (A payload claiming "player": 0 can't even be read: see test_messages.)


# Requirement: a rejected answer changes nothing and is reported only to the
# phone that sent it.
func test_rejected_answers_change_nothing() -> void:
	# Given a started match where Player 1 must answer
	var phones: Array[InMemoryConnection] = _table.start_match()
	_play_until_player_must_answer(phones, 0)
	var before: String = _table.session.current().state.view_for(GameView.TABLE).fingerprint()
	var question: PendingChoice = _table.session.current().state.pending_choice
	_table.forget_messages(phones[1])
	# When Player 1's phone answers an old choice id, then an option index past
	#   the end
	_table.send(phones[0], ProtocolMessage.Kind.ANSWER, {"choice_id": question.choice_id - 1, "option_index": 0})
	_table.send(phones[0], ProtocolMessage.Kind.ANSWER, {"choice_id": question.choice_id, "option_index": question.options.size()})
	_table.tick()
	# Then it gets ANSWER_REJECTED with STALE_CHOICE, then OPTION_OUT_OF_RANGE,
	#   the other phone gets nothing, and the state's fingerprint is unchanged
	var reasons: Array = _table.messages_of(phones[0], ProtocolMessage.Kind.ANSWER_REJECTED).map(func(message: ProtocolMessage) -> int: return message.payload["reason"])
	assert_eq(reasons, [StepResult.Rejection.STALE_CHOICE, StepResult.Rejection.OPTION_OUT_OF_RANGE], "Each bad answer should be refused for its reason.")
	assert_true(_table.messages_of(phones[1], ProtocolMessage.Kind.ANSWER_REJECTED).is_empty(), "The other phone should hear nothing about it.")
	assert_eq(_table.session.current().state.view_for(GameView.TABLE).fingerprint(), before, "Nothing should change.")
	# And a proper answer afterwards is applied
	var choices_before: int = _table.session.current().state.choices_asked
	_table.answer_by(_answers, phones)
	assert_ne(_table.session.current().state.choices_asked, choices_before, "A proper answer should move the match on.")


# Requirement: once the match is over, answers are refused and drops change
# nothing.
func test_after_the_match_ends_answers_are_refused() -> void:
	# Given a match played to its end
	var phones: Array[InMemoryConnection] = _table.start_match()
	for step: int in range(ScriptedCardGame.MAXIMUM_ANSWERS):
		if _table.coordinator.stage() != MatchCoordinator.Stage.PLAYING:
			break
		_table.answer_by(_answers, phones)
	# Then the stage is FINISHED
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.FINISHED, "The match should end.")
	# And an answer from either phone gets ANSWER_REJECTED (GAME_ALREADY_OVER)
	for phone: InMemoryConnection in phones:
		_table.send(phone, ProtocolMessage.Kind.ANSWER, {"choice_id": 1, "option_index": 0})
	_table.tick()
	for phone: InMemoryConnection in phones:
		var rejection: ProtocolMessage = _table.last_of(phone, ProtocolMessage.Kind.ANSWER_REJECTED)
		assert_eq(rejection.payload["reason"] if rejection != null else -1, StepResult.Rejection.GAME_ALREADY_OVER, "Answers after the end should be refused.")
	# And a phone dropping doesn't pause anything
	phones[1].close()
	_table.tick()
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.FINISHED, "A finished match doesn't pause.")



# Requirement: wrong passwords lock out only the device sending them, so a
# stranger can't lock friends out, and repeat offenders wait longer.
func test_wrong_passwords_lock_out_only_that_device() -> void:
	# Given a private lobby
	_table.open()
	_create_private_lobby(_table.join())
	# When one device sends WRONG_PASSWORDS_ALLOWED wrong passwords
	for attempt: int in range(MatchCoordinator.WRONG_PASSWORDS_ALLOWED):
		_join_as("guesser", "guess %d" % attempt)
	# Then that device is locked out, even with the right password
	assert_eq(_rejection_of(_join_as("guesser", "open sesame")), ProtocolMessage.JoinRejection.TOO_MANY_ATTEMPTS, "The guessing device should be locked out.")
	# But a friend's device joins with the password at once
	assert_not_null(_table.last_of(_join_as("friend", "open sesame"), ProtocolMessage.Kind.JOIN_ACCEPTED), "Another device should not be locked out.")
	# And after the lock-out the guesser may try again, and a second round of
	#   wrong passwords locks it out for twice as long
	var second_table: TableWithPhones = TableWithPhones.new()
	_table = second_table
	_table.open()
	_create_private_lobby(_table.join())
	for attempt: int in range(MatchCoordinator.WRONG_PASSWORDS_ALLOWED):
		_join_as("guesser", "guess %d" % attempt)
	_table.tick(MatchCoordinator.LOCKED_OUT_MILLISECONDS + 100)
	for attempt: int in range(MatchCoordinator.WRONG_PASSWORDS_ALLOWED):
		_join_as("guesser", "again %d" % attempt)
	_table.tick(MatchCoordinator.LOCKED_OUT_MILLISECONDS + 100)
	assert_eq(_rejection_of(_join_as("guesser", "open sesame")), ProtocolMessage.JoinRejection.TOO_MANY_ATTEMPTS, "A second lock-out should last twice as long.")


# Requirement: a phone that joins first but never creates the lobby can't hold
# the table.
func test_a_creator_who_never_creates_the_lobby_is_let_go() -> void:
	# Given a phone that joined first and so is creating the lobby
	_table.open()
	var squatter: InMemoryConnection = _table.join()
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.CREATING, "The first phone is creating.")
	# When it says STILL_HERE but sends no CREATE_LOBBY for
	#   CREATE_WITHIN_MILLISECONDS
	_table.tick(MatchCoordinator.CREATE_WITHIN_MILLISECONDS + 100)
	# Then the table is waiting for a creator again and the phone is closed
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.WAITING_FOR_CREATOR, "The table should wait for a new creator.")
	_table.tick(MatchCoordinator.CLOSE_REFUSED_AFTER_MILLISECONDS + 100)
	assert_true(squatter.is_closed(), "The squatting phone should be let go.")


# Requirement: one device flooding the table with silent connections can't push
# out a real phone, so it can't keep a dropped phone from rejoining.
func test_a_flood_of_connections_doesnt_push_out_waiting_phones() -> void:
	# Given an open table and one phone connected but not yet joined
	_table.open()
	var early: InMemoryConnection = _table.new_phone()
	early.be_device("player")
	_table.keep_silent(early)
	_table.tick()
	# When a stranger's device opens MOST_WAITING_CONNECTIONS silent connections
	var flood: Array[InMemoryConnection] = []
	for connection_number: int in range(MatchCoordinator.MOST_WAITING_CONNECTIONS):
		var flooding: InMemoryConnection = _table.new_phone()
		flooding.be_device("stranger")
		_table.keep_silent(flooding)
		flood.append(flooding)
		_table.tick()
	# Then the early phone is still waiting, and the stranger holds no more than
	#   MOST_WAITING_CONNECTIONS_PER_DEVICE (its oldest were closed)
	assert_true(early.is_open(), "A phone already waiting should keep its place.")
	assert_eq(flood.filter(func(phone: InMemoryConnection) -> bool: return phone.is_open()).size(), MatchCoordinator.MOST_WAITING_CONNECTIONS_PER_DEVICE,
			"One device should hold only so many waiting places.")
	# And the early phone can still join
	_table.send(early, ProtocolMessage.Kind.JOIN, {"session_token": _table.coordinator.ticket().session_token, "password": ""})
	_table.tick()
	assert_not_null(_table.last_of(early, ProtocolMessage.Kind.JOIN_ACCEPTED), "The early phone should still be seated.")


# Requirement: a seat keeps only so many unanswered answers, so a phone can't
# make the table hold an endless queue.
func test_a_seat_keeps_only_so_many_waiting_answers() -> void:
	# Given a phone controller over an in-memory connection
	var host: InMemoryTableHost = InMemoryTableHost.new(VariantMessageCodec.new())
	var phone: InMemoryConnection = host.phone_joins()
	var controller: PlayerController = PhonePlayerControllerFactory.new().phone_controller(host.take_new_connections()[0])
	# When the phone sends 20 answers before the table takes any
	for answer_number: int in range(20):
		phone.send(ProtocolMessage.new(ProtocolMessage.Kind.ANSWER, {"choice_id": answer_number, "option_index": 0}))
	controller.poll(16)
	# Then only the newest MOST_WAITING_ANSWERS are kept
	var kept: Array[int] = []
	var answer: SeatAnswer = controller.take_answer()
	while answer != null:
		kept.append(answer.choice_id)
		answer = controller.take_answer()
	assert_eq(kept.size(), PhonePlayerController.MOST_WAITING_ANSWERS, "Only so many answers should wait.")
	assert_eq(kept.back() if not kept.is_empty() else -1, 19, "The newest answers should be the ones kept.")


# Requirement: before the match, a rejoin restores the seat as it was: still
# creating the lobby, or seated in it with everyone told; a token freed when
# its phone left the lobby no longer works.
func test_rejoining_before_the_match() -> void:
	# Given a phone creating the lobby
	_table.open()
	var creator: InMemoryConnection = _table.join()
	var creator_token: String = _table.seat_token_of(creator)
	# When it rejoins on a new connection
	var creator_again: InMemoryConnection = _table.rejoin(creator_token)
	# Then it is told it still creates the lobby
	var accepted: ProtocolMessage = _table.last_of(creator_again, ProtocolMessage.Kind.JOIN_ACCEPTED)
	assert_true(accepted != null and accepted.payload["creates_lobby"], "A creator who rejoins still creates the lobby.")
	# And in the lobby, a rejoin is announced to both seats
	_table.send(creator_again, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Open Table", "visibility": LobbyListing.Visibility.PUBLIC, "password": ""})
	_table.tick()
	var guest: InMemoryConnection = _table.join()
	var guest_token: String = _table.seat_token_of(guest)
	_table.forget_messages(creator_again)
	var guest_again: InMemoryConnection = _table.rejoin(guest_token)
	assert_not_null(_table.last_of(guest_again, ProtocolMessage.Kind.LOBBY_UPDATE), "The rejoined guest should see the lobby.")
	assert_not_null(_table.last_of(creator_again, ProtocolMessage.Kind.LOBBY_UPDATE), "The creator should hear about it.")
	# And once the guest leaves the lobby, its token no longer rejoins
	var leaving_token: String = _table.seat_token_of(guest_again)
	guest_again.close()
	_table.tick()
	assert_eq(_rejection_of(_table.rejoin(leaving_token)), ProtocolMessage.JoinRejection.UNKNOWN_SEAT_TOKEN, "A seat freed in the lobby forgets its token.")

# Requirement: the table's music chooses its theme from the match's setup, so
# the coordinator gives the setup for the match being played, and none before
# a match or once the table is back to a lobby.
func test_the_match_setup_is_known_only_during_a_match() -> void:
	# Given a table with a lobby but no match yet
	_table.open()
	var first: InMemoryConnection = _table.join()
	_table.send(first, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Open Table", "visibility": LobbyListing.Visibility.PUBLIC, "password": ""})
	_table.tick()
	var second: InMemoryConnection = _table.join()
	# Then there is no match setup
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.LOBBY, "The lobby should exist.")
	assert_null(_table.coordinator.match_setup(), "A lobby should have no match setup.")
	# When both seats choose and the match starts
	_table.send(first, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"calligrapher"})
	_table.send(second, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"dancer"})
	_table.tick()
	# Then the setup pairs the Calligrapher with the Dancer under the table's
	#   match seed
	var setup: MatchSetup = _table.coordinator.match_setup()
	assert_not_null(setup, "A match being played should have its setup.")
	if setup != null:
		assert_eq([setup.player_one_artist_id, setup.player_two_artist_id], [&"calligrapher", &"dancer"], "The setup should pair seat 0's Artist with seat 1's.")
		assert_eq(setup.random_seed, 20261295, "The setup should carry the table's match seed.")
	# And when a phone drops, the host ends the paused match and the table is
	#   back in its lobby, there is no match setup again
	second.close()
	_table.tick()
	assert_true(_table.coordinator.end_match(), "The host should be able to end the paused match.")
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.LOBBY, "The table should be back in its lobby.")
	assert_null(_table.coordinator.match_setup(), "A lobby after a match should have no match setup.")


# --- Helpers ---

## Each element as text, so lists compare by content whatever their array type.
func _each_as_text(elements: Array) -> Array[String]:
	# Plain-English implementation:
	# 1. Return var_to_str of each element, in order.
	var texts: Array[String] = []
	for element: Variant in elements:
		texts.append(var_to_str(element))
	return texts


## The reason in the phone's JOIN_REJECTED, or -1 when it got none.
func _rejection_of(phone: InMemoryConnection) -> int:
	# Plain-English implementation:
	# 1. Return the reason of the phone's last JOIN_REJECTED, or -1.
	var rejected: ProtocolMessage = _table.last_of(phone, ProtocolMessage.Kind.JOIN_REJECTED)
	return rejected.payload["reason"] if rejected != null else -1


## A new phone, standing for device `device_key`, that has sent JOIN with
## `password`, and one tick has passed.
func _join_as(device_key: String, password: String) -> InMemoryConnection:
	# Plain-English implementation:
	# 1. Make a new phone, make it stand for the device, send JOIN and tick.
	var phone: InMemoryConnection = _table.new_phone()
	phone.be_device(device_key)
	_table.send(phone, ProtocolMessage.Kind.JOIN, {"session_token": _table.coordinator.ticket().session_token, "password": password})
	_table.tick()
	return phone


## The creator makes the private lobby "Friday Night" with "open sesame".
func _create_private_lobby(creator: InMemoryConnection) -> void:
	# Plain-English implementation:
	# 1. Send CREATE_LOBBY with those settings and tick.
	_table.send(creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Friday Night", "visibility": LobbyListing.Visibility.PRIVATE, "password": "open sesame"})
	_table.tick()


## Answers by the scripted answers until `player` must answer.
func _play_until_player_must_answer(phones: Array[InMemoryConnection], player: int) -> void:
	# Plain-English implementation:
	# 1. While someone else must answer (at most 50 answers), answer for them.
	# 2. Assert it is now `player`'s question.
	for step: int in range(50):
		if _table.session.current().state.pending_choice.answering_player == player:
			break
		_table.answer_by(_answers, phones)
	assert_eq(_table.session.current().state.pending_choice.answering_player, player, "It should be player %d's question." % player)
