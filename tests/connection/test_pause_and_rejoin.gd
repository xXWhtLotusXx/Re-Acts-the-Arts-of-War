extends GutTest

## Requirements for a phone dropping and coming back (step 3.3), with in-memory
## phones and the real cards.

var _table: TableWithPhones
var _answers: AnswerPolicy = VariedScriptedAnswers.new()


func before_each() -> void:
	# Plain-English implementation:
	# 1. Start each test with a fresh table.
	_table = TableWithPhones.new()


# Requirement: when a seated phone drops, or goes silent, the match pauses and
# everyone is told.
func test_a_drop_pauses_the_match() -> void:
	# Given a started match
	var phones: Array[InMemoryConnection] = _table.start_match()
	_play_until_player_must_answer(phones, 0)
	# When Player 2's phone's connection closes
	phones[1].close()
	_table.tick()
	# Then the stage is PAUSED and Player 1's phone gets PAUSED (absent seats
	#   [1])
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.PAUSED, "A drop should pause the match.")
	var paused: ProtocolMessage = _table.last_of(phones[0], ProtocolMessage.Kind.PAUSED)
	assert_eq(paused.payload["absent_seats"] if paused != null else [], [1], "Player 1 should hear that seat 1 is missing.")
	# And an answer Player 1 sends meanwhile is not applied yet
	var choices_before: int = _table.session.current().state.choices_asked
	_answer_for(phones, 0)
	assert_eq(_table.session.current().state.choices_asked, choices_before, "Answers wait while paused.")
	# And the same happens when a phone's connection stays open but it sends
	#   nothing (not even STILL_HERE) for SILENCE_LIMIT_MILLISECONDS
	var silent_table: TableWithPhones = TableWithPhones.new()
	var silent_phones: Array[InMemoryConnection] = silent_table.start_match()
	silent_table.keep_silent(silent_phones[1])
	silent_table.tick(ProtocolMessage.SILENCE_LIMIT_MILLISECONDS + 100)
	assert_true(silent_phones[1].is_open(), "The silent phone's connection still looks open.")
	assert_eq(silent_table.coordinator.stage(), MatchCoordinator.Stage.PAUSED, "Silence should pause the match too.")


# Requirement: when both phones drop, play resumes only when both are back.
func test_both_phones_dropping() -> void:
	# Given a started match
	var phones: Array[InMemoryConnection] = _table.start_match()
	var tokens: Array[String] = [_table.seat_token_of(phones[0]), _table.seat_token_of(phones[1])]
	# When both phones' connections close
	phones[0].close()
	phones[1].close()
	_table.tick()
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.PAUSED, "Both dropping should pause.")
	# Then the first phone to rejoin is told the match is paused for the seat
	#   still absent
	var first_back: InMemoryConnection = _table.rejoin(tokens[0])
	var paused: ProtocolMessage = _table.last_of(first_back, ProtocolMessage.Kind.PAUSED)
	assert_eq(paused.payload["absent_seats"] if paused != null else [], [1], "The first back should hear seat 1 is still missing.")
	# And after one rejoins the match stays paused; after both, it resumes
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.PAUSED, "One phone back isn't enough.")
	var second_back: InMemoryConnection = _table.rejoin(tokens[1])
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.PLAYING, "Both back resumes the match.")
	for phone: InMemoryConnection in [first_back, second_back]:
		assert_not_null(_table.last_of(phone, ProtocolMessage.Kind.RESUMED), "Both phones should hear the match resumed.")


# Requirement: a phone rejoins its seat with its seat token, sees the current
# position at once, and play resumes; answers sent during the pause then apply.
func test_rejoining_restores_the_seat_and_resumes() -> void:
	# Given the paused match from a drop by Player 2, with Player 1's answer
	#   waiting
	var phones: Array[InMemoryConnection] = _table.start_match()
	_play_until_player_must_answer(phones, 0)
	var token: String = _table.seat_token_of(phones[1])
	phones[1].close()
	_table.tick()
	var choices_before: int = _table.session.current().state.choices_asked
	_answer_for(phones, 0)
	var view_at_rejoin: String = var_to_str(_table.session.current().state.view_for(1).visible_state)
	# When a new connection sends REJOIN with the session token and Player 2's
	#   seat token
	var back: InMemoryConnection = _table.rejoin(token)
	# Then it gets JOIN_ACCEPTED (seat 1, with a new seat token, so a token that
	#   leaked works once at most) and a VIEW_UPDATE equal to view_for(Player 2)
	var accepted: ProtocolMessage = _table.last_of(back, ProtocolMessage.Kind.JOIN_ACCEPTED)
	assert_eq(accepted.payload["seat"] if accepted != null else -1, 1, "It should get its own seat back.")
	assert_ne(_table.seat_token_of(back), token, "Rejoining should hand out a new seat token.")
	var updates: Array[ProtocolMessage] = _table.messages_of(back, ProtocolMessage.Kind.VIEW_UPDATE)
	assert_false(updates.is_empty(), "It should see the position at once.")
	assert_eq(var_to_str(updates[0].payload["view"]) if not updates.is_empty() else "", view_at_rejoin, "Its first view should be Player 2's view of the position it rejoined.")
	# And both phones get RESUMED, the stage is PLAYING, and Player 1's waiting
	#   answer is then applied
	assert_not_null(_table.last_of(phones[0], ProtocolMessage.Kind.RESUMED), "Player 1 should hear the match resumed.")
	assert_not_null(_table.last_of(back, ProtocolMessage.Kind.RESUMED), "The rejoined phone should hear it too.")
	_table.tick()
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.PLAYING, "The match should be playing again.")
	assert_gt(_table.session.current().state.choices_asked, choices_before, "Player 1's waiting answer should now be applied.")
	# And the old seat token no longer rejoins
	var replayed_token: InMemoryConnection = _table.rejoin(token)
	var refused: ProtocolMessage = _table.last_of(replayed_token, ProtocolMessage.Kind.JOIN_REJECTED)
	assert_eq(refused.payload["reason"] if refused != null else -1, ProtocolMessage.JoinRejection.UNKNOWN_SEAT_TOKEN, "A used seat token should not work again.")


# Requirement: a rejoin on a new connection replaces the old one, even when the
# old one still looks open (the phone has left it).
func test_rejoining_replaces_a_connection_that_still_looks_open() -> void:
	# Given a started match
	var phones: Array[InMemoryConnection] = _table.start_match()
	# When Player 2's phone sends REJOIN on a new connection while its old one is
	#   still open
	var replacement: InMemoryConnection = _table.rejoin(_table.seat_token_of(phones[1]))
	_table.tick(MatchCoordinator.CLOSE_REFUSED_AFTER_MILLISECONDS + 100)
	# Then the old connection is closed (a moment later, so the close goes out), the new one is seated, and the match
	#   doesn't pause
	assert_true(phones[1].is_closed(), "The old connection should be closed.")
	assert_not_null(_table.last_of(replacement, ProtocolMessage.Kind.JOIN_ACCEPTED), "The new connection should be seated.")
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.PLAYING, "Replacing a connection shouldn't pause the match.")


# Requirement: rejoining while your own question is open lets you answer it.
func test_rejoining_while_your_question_is_open() -> void:
	# Given a match where Player 2 must answer, and Player 2's phone drops
	var phones: Array[InMemoryConnection] = _table.start_match()
	_play_until_player_must_answer(phones, 1)
	var token: String = _table.seat_token_of(phones[1])
	phones[1].close()
	_table.tick()
	# When it rejoins
	var back: InMemoryConnection = _table.rejoin(token)
	# Then its VIEW_UPDATE holds the open question with its options
	var updates: Array[ProtocolMessage] = _table.messages_of(back, ProtocolMessage.Kind.VIEW_UPDATE)
	var question: Dictionary = updates[0].payload["view"]["pending_choice"] if not updates.is_empty() else {}
	assert_eq(question.get("answering_player", -1), 1, "The rejoined phone should see its own open question.")
	assert_true(question.has("options"), "It should see the question's options.")
	# And answering it then is applied
	var choices_before: int = _table.session.current().state.choices_asked
	var rejoined_phones: Array[InMemoryConnection] = [phones[0], back]
	_table.answer_by(_answers, rejoined_phones)
	assert_gt(_table.session.current().state.choices_asked, choices_before, "Its answer should be applied.")


# Requirement: an answer resent after rejoining, for a question already
# answered, is harmless.
func test_a_duplicate_answer_after_rejoining_is_rejected_harmlessly() -> void:
	# Given Player 1 answered a question, then dropped and rejoined
	var phones: Array[InMemoryConnection] = _table.start_match()
	_play_until_player_must_answer(phones, 0)
	var command: Command = _answers.answer_for(_table.session.current().state)
	_table.answer_by(_answers, phones)
	var token: String = _table.seat_token_of(phones[0])
	phones[0].close()
	_table.tick()
	var back: InMemoryConnection = _table.rejoin(token)
	var before: String = _table.session.current().state.view_for(GameView.TABLE).fingerprint()
	# When the phone sends the same answer again
	_table.send(back, ProtocolMessage.Kind.ANSWER, {"choice_id": command.choice_id, "option_index": command.option_index})
	_table.tick()
	# Then it gets ANSWER_REJECTED (STALE_CHOICE) and the state is unchanged
	var rejection: ProtocolMessage = _table.last_of(back, ProtocolMessage.Kind.ANSWER_REJECTED)
	var reason: int = rejection.payload["reason"] if rejection != null else -1
	assert_true(reason in [StepResult.Rejection.STALE_CHOICE, StepResult.Rejection.WRONG_PLAYER], "A repeated answer should be refused as old.")
	assert_eq(_table.session.current().state.view_for(GameView.TABLE).fingerprint(), before, "Nothing should change.")


# Requirement: only a real seat token, for this table and this protocol
# version, rejoins; a rejoin needs no password, even in a private lobby.
func test_a_bad_rejoin_is_refused() -> void:
	# Given a paused match from a private lobby
	_table.open()
	var creator: InMemoryConnection = _table.join()
	_table.send(creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Friday Night", "visibility": LobbyListing.Visibility.PRIVATE, "password": "open sesame"})
	_table.tick()
	var guest: InMemoryConnection = _table.join("open sesame")
	_table.send(creator, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"calligrapher"})
	_table.send(guest, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"dancer"})
	_table.tick()
	var token: String = _table.seat_token_of(guest)
	guest.close()
	_table.tick()
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.PAUSED, "The match should be paused.")
	# When connections send REJOIN with the right session token but the seat
	#   token "5ea799", with a real seat token but another table's session token,
	#   and with a real seat token in protocol version PROTOCOL_VERSION + 1
	var unknown: InMemoryConnection = _table.rejoin("5ea799")
	var other_table: InMemoryConnection = _table.rejoin(token, "5e55ff")
	var newer: InMemoryConnection = _table.new_phone()
	var newer_rejoin: ProtocolMessage = ProtocolMessage.new(ProtocolMessage.Kind.REJOIN, {"session_token": _table.coordinator.ticket().session_token, "seat_token": token})
	newer_rejoin.protocol_version = ProtocolMessage.PROTOCOL_VERSION + 1
	newer.send(newer_rejoin)
	_table.tick(MatchCoordinator.CLOSE_REFUSED_AFTER_MILLISECONDS + 100)
	# Then they get JOIN_REJECTED with UNKNOWN_SEAT_TOKEN, WRONG_SESSION and
	#   VERSION_MISMATCH, each is closed, and the match stays paused
	var expected: Array = [[unknown, ProtocolMessage.JoinRejection.UNKNOWN_SEAT_TOKEN], [other_table, ProtocolMessage.JoinRejection.WRONG_SESSION], [newer, ProtocolMessage.JoinRejection.VERSION_MISMATCH]]
	for pair: Array in expected:
		var rejected: ProtocolMessage = _table.last_of(pair[0], ProtocolMessage.Kind.JOIN_REJECTED)
		assert_eq(rejected.payload["reason"] if rejected != null else -1, pair[1], "A bad rejoin should be refused for its reason.")
		assert_true((pair[0] as InMemoryConnection).is_closed(), "A refused rejoin should be closed.")
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.PAUSED, "The match stays paused.")
	# And a REJOIN with the right tokens is accepted without any password
	var back: InMemoryConnection = _table.rejoin(token)
	assert_not_null(_table.last_of(back, ProtocolMessage.Kind.JOIN_ACCEPTED), "The seat token alone should rejoin a private lobby.")
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.PLAYING, "The match should resume.")



# Requirement: an answer a phone sent just before it dropped is not lost: once
# the phone rejoins, it is applied without being sent again.
func test_an_answer_sent_just_before_a_drop_is_kept() -> void:
	# Given a match where Player 1 must answer
	var phones: Array[InMemoryConnection] = _table.start_match()
	_play_until_player_must_answer(phones, 0)
	var token: String = _table.seat_token_of(phones[0])
	var command: Command = _answers.answer_for(_table.session.current().state)
	var choices_before: int = _table.session.current().state.choices_asked
	# When Player 1's phone sends its answer and drops before the table has
	#   applied it (the table reads it, but the drop pauses the match first)
	_table.send(phones[0], ProtocolMessage.Kind.ANSWER, {"choice_id": command.choice_id, "option_index": command.option_index})
	phones[0].close()
	_table.tick()
	assert_eq(_table.coordinator.stage(), MatchCoordinator.Stage.PAUSED, "The drop should pause the match.")
	assert_eq(_table.session.current().state.choices_asked, choices_before, "The answer waits while paused.")
	# And the phone rejoins without sending the answer again
	var back: InMemoryConnection = _table.rejoin(token)
	_table.tick()
	# Then the answer has been applied
	assert_gt(_table.session.current().state.choices_asked, choices_before, "The kept answer should be applied after the rejoin.")
	# And a resent copy of it is refused as old, changing nothing
	var after: String = _table.session.current().fingerprint()
	_table.send(back, ProtocolMessage.Kind.ANSWER, {"choice_id": command.choice_id, "option_index": command.option_index})
	_table.tick()
	assert_eq(_table.session.current().fingerprint(), after, "A resent copy should change nothing.")


# Requirement: an answer still unread in the old connection when the rejoin
# arrives, in the same frame, is not lost either.
func test_an_answer_unread_when_the_rejoin_arrives_is_kept() -> void:
	# Given a match where Player 1 must answer
	var phones: Array[InMemoryConnection] = _table.start_match()
	_play_until_player_must_answer(phones, 0)
	var token: String = _table.seat_token_of(phones[0])
	var command: Command = _answers.answer_for(_table.session.current().state)
	var choices_before: int = _table.session.current().state.choices_asked
	# When Player 1's old connection sends its answer, and a new connection
	#   rejoins the seat before the table has read anything (both are handled in
	#   the same frame, the rejoin first)
	_table.send(phones[0], ProtocolMessage.Kind.ANSWER, {"choice_id": command.choice_id, "option_index": command.option_index})
	var back: InMemoryConnection = _table.rejoin(token)
	_table.tick()
	# Then the answer from the old connection has been applied, without being
	#   sent again
	assert_not_null(_table.last_of(back, ProtocolMessage.Kind.JOIN_ACCEPTED), "The rejoin should be accepted.")
	assert_gt(_table.session.current().state.choices_asked, choices_before, "The answer unread in the old connection should be applied.")

# --- Helpers ---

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


## `player`'s phone sends the scripted answer to the pending question, and one
## tick passes.
func _answer_for(phones: Array[InMemoryConnection], player: int) -> void:
	# Plain-English implementation:
	# 1. Work out the scripted answer and send it from that player's phone; tick.
	var command: Command = _answers.answer_for(_table.session.current().state)
	_table.send(phones[player], ProtocolMessage.Kind.ANSWER, {"choice_id": command.choice_id, "option_index": command.option_index})
	_table.tick()
