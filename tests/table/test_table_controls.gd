extends GutTest

## Requirements for the host's controls at the table (step 4.6): remove a
## player, end a paused match, start a new lobby. The table takes no gameplay
## input (vetting rule V22).

const REMOVED: ProtocolMessage.JoinRejection = ProtocolMessage.JoinRejection.REMOVED_BY_TABLE


func _public_lobby(table: TableWithPhones) -> Array[InMemoryConnection]:
	# Plain-English implementation:
	# 1. Open the table; the first phone creates the public lobby "Den"; a
	#    second phone joins. Return both phones.
	table.open()
	var creator: InMemoryConnection = table.join()
	table.send(creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Den", "visibility": LobbyListing.Visibility.PUBLIC, "password": ""})
	table.tick()
	var second: InMemoryConnection = table.join()
	var phones: Array[InMemoryConnection] = [creator, second]
	return phones


func _was_removed(table: TableWithPhones, phone: InMemoryConnection) -> bool:
	# Plain-English implementation:
	# 1. Return whether the phone's last JOIN_REJECTED says REMOVED_BY_TABLE.
	var refusal: ProtocolMessage = table.last_of(phone, ProtocolMessage.Kind.JOIN_REJECTED)
	return refusal != null and refusal.payload["reason"] == REMOVED


func _closes_after_the_refusal_delay(table: TableWithPhones, phone: InMemoryConnection) -> bool:
	# Plain-English implementation:
	# 1. Tick past the refusal delay and return whether the phone is closed.
	table.tick(MatchCoordinator.CLOSE_REFUSED_AFTER_MILLISECONDS + 100)
	return phone.is_closed()


# Requirement: the host can free a seat held by a phone that hasn't chosen an
# Artist; that phone is refused and closed, and its seat token forgotten.
func test_removing_a_squatter_frees_the_seat_and_closes_its_phone() -> void:
	# Given a public lobby with two phones seated, the second without an Artist
	var table: TableWithPhones = TableWithPhones.new()
	var phones: Array[InMemoryConnection] = _public_lobby(table)
	var squatter_token: String = table.seat_token_of(phones[1])
	table.forget_messages(phones[0])
	# When the host removes seat 1
	var removed: bool = table.coordinator.remove_seat(1)
	table.tick()
	# Then the second phone receives JOIN_REJECTED with REMOVED_BY_TABLE and is
	#   closed after the refusal delay
	assert_true(removed, "An Artist-less seat should be removable.")
	assert_true(_was_removed(table, phones[1]), "The removed phone should be told why.")
	assert_true(_closes_after_the_refusal_delay(table, phones[1]), "The removed phone should be closed.")
	# And the first phone receives a LOBBY_UPDATE with seat 1 empty
	assert_eq(table.last_of(phones[0], ProtocolMessage.Kind.LOBBY_UPDATE).payload["seats_present"], [true, false], "The lobby should show seat 2 free.")
	# And a REJOIN with the removed seat token is refused as UNKNOWN_SEAT_TOKEN
	var returning: InMemoryConnection = table.rejoin(squatter_token)
	assert_eq(table.last_of(returning, ProtocolMessage.Kind.JOIN_REJECTED).payload["reason"], ProtocolMessage.JoinRejection.UNKNOWN_SEAT_TOKEN, "The removed seat token should be forgotten.")
	# And a new phone can take seat 1
	var newcomer: InMemoryConnection = table.join()
	assert_eq(table.last_of(newcomer, ProtocolMessage.Kind.JOIN_ACCEPTED).payload["seat"], 1, "A new phone should take the freed seat.")
	# And removing the creator's seat while CREATING starts a new lobby with a
	#   new QR code, so the removed phone can't simply join and create again
	var creating_table: TableWithPhones = TableWithPhones.new()
	var old_token: String = creating_table.open()
	var creator: InMemoryConnection = creating_table.join()
	assert_true(creating_table.coordinator.remove_seat(0), "The creator's seat should be removable while creating.")
	assert_eq(creating_table.coordinator.stage(), MatchCoordinator.Stage.WAITING_FOR_CREATOR, "With the creator gone, the table should wait for a new one.")
	assert_ne(creating_table.coordinator.ticket().session_token, old_token, "Removing the creator should change the QR code.")
	creating_table.tick()
	assert_true(_was_removed(creating_table, creator), "The creator should be told why.")
	var returning_creator: InMemoryConnection = creating_table.new_phone()
	creating_table.send(returning_creator, ProtocolMessage.Kind.JOIN, {"session_token": old_token, "password": ""})
	creating_table.tick()
	assert_eq(creating_table.last_of(returning_creator, ProtocolMessage.Kind.JOIN_REJECTED).payload["reason"], ProtocolMessage.JoinRejection.WRONG_SESSION, "The removed creator's old QR code shouldn't work.")


# Requirement: a player who has chosen an Artist can't be removed.
func test_a_player_with_an_artist_cannot_be_removed() -> void:
	# Given a lobby where seat 0 has chosen the Calligrapher
	var table: TableWithPhones = TableWithPhones.new()
	var phones: Array[InMemoryConnection] = _public_lobby(table)
	table.send(phones[0], ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"calligrapher"})
	table.tick()
	# When the host tries to remove seat 0
	var removed: bool = table.coordinator.remove_seat(0)
	table.tick(MatchCoordinator.CLOSE_REFUSED_AFTER_MILLISECONDS + 100)
	# Then it is refused and the phone stays seated and open
	assert_false(removed, "A player who has chosen an Artist should stay.")
	assert_true(phones[0].is_open(), "Their phone should stay open.")
	assert_eq(table.coordinator.lobby_summary().seated_players, [0, 1] as Array[int], "Both seats should stay taken.")
	# And removing an empty seat is refused too
	table.coordinator.remove_seat(1)
	assert_false(table.coordinator.remove_seat(1), "An empty seat can't be removed.")


# Requirement: the host can end a match that stays paused; no winner, back to
# the lobby.
func test_ending_a_paused_match_goes_back_to_the_lobby() -> void:
	# Given a match paused because seat 1's phone dropped
	var table: TableWithPhones = TableWithPhones.new()
	var phones: Array[InMemoryConnection] = table.start_match()
	var dropped_token: String = table.seat_token_of(phones[1])
	phones[1].close()
	table.tick()
	assert_eq(table.coordinator.stage(), MatchCoordinator.Stage.PAUSED, "A drop should pause the match.")
	table.forget_messages(phones[0])
	# When the host ends the match
	var ended: bool = table.coordinator.end_match()
	table.tick()
	# Then seat 0's phone receives MATCH_ENDED_BY_TABLE then a LOBBY_UPDATE
	#   with seat 1 empty and no Artists chosen
	assert_true(ended, "A paused match should be endable.")
	var kinds: Array = table.messages(phones[0]).map(func(message: ProtocolMessage) -> ProtocolMessage.Kind: return message.kind)
	var ended_at: int = kinds.find(ProtocolMessage.Kind.MATCH_ENDED_BY_TABLE)
	assert_gt(ended_at, -1, "The present phone should be told the match was ended.")
	assert_gt(kinds.find(ProtocolMessage.Kind.LOBBY_UPDATE, ended_at), ended_at, "A lobby update should follow.")
	var update: ProtocolMessage = table.last_of(phones[0], ProtocolMessage.Kind.LOBBY_UPDATE)
	assert_eq(update.payload["seats_present"], [true, false], "Seat 2 should be free.")
	assert_eq(update.payload["artists_chosen"], [&"", &""], "No Artist should stay chosen.")
	# And the stage is LOBBY, with no table view (no match)
	assert_eq(table.coordinator.stage(), MatchCoordinator.Stage.LOBBY, "The table should be back in the lobby.")
	assert_null(table.coordinator.table_view(), "No match should be shown.")
	# And the old seat 1 token is refused on REJOIN
	var returning: InMemoryConnection = table.rejoin(dropped_token)
	assert_eq(table.last_of(returning, ProtocolMessage.Kind.JOIN_REJECTED).payload["reason"], ProtocolMessage.JoinRejection.UNKNOWN_SEAT_TOKEN, "The dropped seat should be forgotten.")
	# And a new phone can join and a new match can start
	var newcomer: InMemoryConnection = table.join()
	table.send(phones[0], ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"calligrapher"})
	table.send(newcomer, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"dancer"})
	table.tick()
	assert_eq(table.coordinator.stage(), MatchCoordinator.Stage.PLAYING, "A new match should start.")
	assert_eq(table.session.command_log().size(), 0, "The new match should start afresh, with no answers from the old one.")


# Requirement: a match being played can't be ended, replaced or emptied from
# the table.
func test_a_match_being_played_cannot_be_ended_or_replaced() -> void:
	# Given a match being played with both phones present
	var table: TableWithPhones = TableWithPhones.new()
	var phones: Array[InMemoryConnection] = table.start_match()
	var session_token: String = table.coordinator.ticket().session_token
	# When the host tries to end it, to start a new lobby, and to remove seat 1
	var ended: bool = table.coordinator.end_match()
	var new_lobby: Error = table.coordinator.new_lobby()
	var removed: bool = table.coordinator.remove_seat(1)
	table.tick(MatchCoordinator.CLOSE_REFUSED_AFTER_MILLISECONDS + 100)
	# Then each is refused
	assert_false(ended, "A match being played can't be ended from the table.")
	assert_eq(new_lobby, ERR_UNAVAILABLE, "A new lobby can't replace a match being played.")
	assert_false(removed, "A player can't be removed from a match being played.")
	# And the stage stays PLAYING, both phones stay open, the ticket is the
	#   same, and no phone receives MATCH_ENDED_BY_TABLE or JOIN_REJECTED
	assert_eq(table.coordinator.stage(), MatchCoordinator.Stage.PLAYING, "The match should go on.")
	assert_eq(table.coordinator.ticket().session_token, session_token, "The QR code should stay the same.")
	for phone: InMemoryConnection in phones:
		assert_true(phone.is_open(), "Both phones should stay open.")
		assert_eq(table.messages_of(phone, ProtocolMessage.Kind.MATCH_ENDED_BY_TABLE).size(), 0, "No phone should be told the match ended.")
		assert_eq(table.messages_of(phone, ProtocolMessage.Kind.JOIN_REJECTED).size(), 0, "No phone should be removed.")


# Requirement: a phone that has gone quiet but is still connected is told why
# when the host ends the paused match.
func test_ending_a_match_tells_a_quiet_phone_it_was_removed() -> void:
	# Given a match paused because seat 1's phone went silent (still connected)
	var table: TableWithPhones = TableWithPhones.new()
	var phones: Array[InMemoryConnection] = table.start_match()
	table.keep_silent(phones[1])
	table.tick(ProtocolMessage.SILENCE_LIMIT_MILLISECONDS + 100)
	assert_eq(table.coordinator.stage(), MatchCoordinator.Stage.PAUSED, "Silence should pause the match.")
	assert_false(phones[1].is_closed(), "The quiet phone should still be connected.")
	# When the host ends the match
	table.coordinator.end_match()
	table.tick()
	# Then the quiet phone receives JOIN_REJECTED with REMOVED_BY_TABLE and is
	#   closed, while the present phone stays seated
	assert_true(_was_removed(table, phones[1]), "The quiet phone should be told why.")
	assert_true(_closes_after_the_refusal_delay(table, phones[1]), "The quiet phone should be closed.")
	assert_eq(table.coordinator.lobby_summary().seated_players, [0] as Array[int], "The present phone should stay seated.")


# Requirement: while a match is paused, the host can only end it: not remove
# a player nor start a new lobby.
func test_a_paused_match_can_only_be_ended() -> void:
	# Given a match paused because seat 1's phone dropped
	var table: TableWithPhones = TableWithPhones.new()
	var phones: Array[InMemoryConnection] = table.start_match()
	phones[1].close()
	table.tick()
	# When the host tries to remove seat 0 and to start a new lobby
	var removed: bool = table.coordinator.remove_seat(0)
	var new_lobby: Error = table.coordinator.new_lobby()
	# Then both are refused and the match stays paused
	assert_false(removed, "No player can be removed from a paused match.")
	assert_eq(new_lobby, ERR_UNAVAILABLE, "A new lobby can't replace a paused match.")
	assert_eq(table.coordinator.stage(), MatchCoordinator.Stage.PAUSED, "The match should stay paused.")


# Requirement: emptying the table by removing its only phone keeps each
# device's wrong-password lock-outs (a stranger shouldn't gain by it).
func test_removing_the_last_phone_keeps_password_lock_outs() -> void:
	# Given a private lobby whose creator is alone, and a guessing device that
	#   has used up its wrong passwords
	var table: TableWithPhones = TableWithPhones.new()
	table.open()
	var creator: InMemoryConnection = table.join()
	table.send(creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Den", "visibility": LobbyListing.Visibility.PRIVATE, "password": "inkwell-42"})
	table.tick()
	for attempt: int in range(MatchCoordinator.WRONG_PASSWORDS_ALLOWED):
		table.join("wrong-guess")
	# When the host removes the creator and a new creator makes a new private
	#   lobby with the same password
	assert_true(table.coordinator.remove_seat(0), "The lone creator should be removable.")
	var new_creator: InMemoryConnection = table.join()
	table.send(new_creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Den", "visibility": LobbyListing.Visibility.PRIVATE, "password": "inkwell-42"})
	table.tick()
	# Then the guessing device is still locked out, even with the right
	#   password (in-memory phones share one device key)
	var guesser: InMemoryConnection = table.join("inkwell-42")
	assert_eq(table.last_of(guesser, ProtocolMessage.Kind.JOIN_REJECTED).payload["reason"], ProtocolMessage.JoinRejection.TOO_MANY_ATTEMPTS, "Removing a seat shouldn't lift a lock-out.")


# Requirement: after a finished match the host can start a new lobby.
func test_a_new_lobby_can_follow_a_finished_match() -> void:
	# Given a scripted match played to its end (FINISHED)
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	while game.answer_once():
		pass
	var table: TableWithPhones = game.table
	assert_eq(table.coordinator.stage(), MatchCoordinator.Stage.FINISHED, "The scripted match should finish.")
	var old_token: String = table.coordinator.ticket().session_token
	# When the host starts a new lobby
	var started: Error = table.coordinator.new_lobby()
	table.tick()
	# Then the phones still connected receive JOIN_REJECTED with
	#   REMOVED_BY_TABLE
	assert_eq(started, OK, "A new lobby should follow a finished match.")
	for phone: InMemoryConnection in game.phones():
		assert_true(_was_removed(table, phone), "Each phone still at the table should be told why.")
	# And the stage is WAITING_FOR_CREATOR with a new session token
	assert_eq(table.coordinator.stage(), MatchCoordinator.Stage.WAITING_FOR_CREATOR, "The table should wait for a new creator.")
	assert_ne(table.coordinator.ticket().session_token, old_token, "The new lobby should have a new QR code.")
	assert_null(table.coordinator.table_view(), "The finished match should no longer be shown.")


# Requirement: ending a paused match whose every phone has gone waits for a
# new creator rather than an empty lobby.
func test_ending_a_match_with_no_phone_left_waits_for_a_creator() -> void:
	# Given a match paused because both phones dropped
	var table: TableWithPhones = TableWithPhones.new()
	var phones: Array[InMemoryConnection] = table.start_match()
	phones[0].close()
	phones[1].close()
	table.tick()
	assert_eq(table.coordinator.stage(), MatchCoordinator.Stage.PAUSED, "The drops should pause the match.")
	# When the host ends the match
	assert_true(table.coordinator.end_match(), "A paused match should be endable.")
	# Then the stage is WAITING_FOR_CREATOR
	assert_eq(table.coordinator.stage(), MatchCoordinator.Stage.WAITING_FOR_CREATOR, "With nobody left, the table should wait for a creator.")
	# And the next phone to join creates a lobby
	var next: InMemoryConnection = table.join()
	assert_true(table.last_of(next, ProtocolMessage.Kind.JOIN_ACCEPTED).payload["creates_lobby"], "The next phone should create the lobby.")


# Requirement: a new lobby frees every seat and changes the QR code, so the
# old session token stops working.
func test_a_new_lobby_frees_every_seat_and_changes_the_qr_code() -> void:
	# Given a private lobby with two phones seated
	var table: TableWithPhones = TableWithPhones.new()
	var old_token: String = table.open()
	var creator: InMemoryConnection = table.join()
	table.send(creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Den", "visibility": LobbyListing.Visibility.PRIVATE, "password": "inkwell-42"})
	table.tick()
	var second: InMemoryConnection = table.join("inkwell-42")
	# When the host starts a new lobby
	var started: Error = table.coordinator.new_lobby()
	table.tick()
	# Then both phones receive JOIN_REJECTED with REMOVED_BY_TABLE and close
	assert_eq(started, OK, "A new lobby should start.")
	for phone: InMemoryConnection in [creator, second]:
		assert_true(_was_removed(table, phone), "Each seated phone should be told why.")
	assert_true(_closes_after_the_refusal_delay(table, creator) and second.is_closed(), "Both phones should be closed.")
	# And the stage is WAITING_FOR_CREATOR with a new session token (the fixed
	#   test secrets number every ticket after the first, so it differs)
	assert_eq(table.coordinator.stage(), MatchCoordinator.Stage.WAITING_FOR_CREATOR, "The table should wait for a new creator.")
	var new_token: String = table.coordinator.ticket().session_token
	assert_ne(new_token, old_token, "The QR code should change.")
	assert_eq(table.coordinator.lobby_summary().seated_players, [] as Array[int], "Every seat should be free.")
	# And a JOIN with the old session token is refused as WRONG_SESSION
	var stale: InMemoryConnection = table.new_phone()
	table.send(stale, ProtocolMessage.Kind.JOIN, {"session_token": old_token, "password": ""})
	table.tick()
	assert_eq(table.last_of(stale, ProtocolMessage.Kind.JOIN_REJECTED).payload["reason"], ProtocolMessage.JoinRejection.WRONG_SESSION, "The old QR code should stop working.")
	# And a JOIN with the new one creates the new lobby, with no password
	var fresh: InMemoryConnection = table.join()
	assert_true(table.last_of(fresh, ProtocolMessage.Kind.JOIN_ACCEPTED).payload["creates_lobby"], "The new QR code should create a new lobby.")


# Requirement: the screen offers only the controls that apply now, and no
# gameplay control at all.
func test_the_controls_offer_only_what_applies_now() -> void:
	# Given the table controls over a coordinator
	var controls: TableControls = TableControls.new()
	add_child_autofree(controls)
	var table: TableWithPhones = TableWithPhones.new()
	var phones: Array[InMemoryConnection] = _public_lobby(table)
	table.send(phones[0], ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"calligrapher"})
	table.tick()
	var removals: Array[int] = []
	controls.remove_seat_requested.connect(func(seat: int) -> void: removals.append(seat))
	# Then in a lobby with an Artist-less seat 1 they offer "Remove player 2"
	#   and "New lobby", on screen, and pressing "Remove player 2" asks to
	#   free seat 1
	controls.update_for(table.coordinator.lobby_summary())
	assert_eq(controls.controls_shown(), ["Remove player 2", "New lobby"] as Array[String], "The lobby should offer removal of the Artist-less player and a new lobby.")
	await get_tree().process_frame
	var screen: Rect2 = controls.get_viewport().get_visible_rect()
	for rectangle: Rect2 in controls.control_rectangles():
		assert_true(screen.encloses(rectangle), "Each control should be on screen, not %s." % rectangle)
	assert_true(controls.press("Remove player 2"), "The removal should be pressable.")
	assert_eq(removals, [1] as Array[int], "Pressing it should ask to free seat 1.")
	assert_false(controls.press("Remove player 1"), "A player with an Artist shouldn't be removable.")
	# And while the match is played they offer nothing
	table.send(phones[1], ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"dancer"})
	table.tick()
	controls.update_for(table.coordinator.lobby_summary())
	assert_eq(controls.controls_shown(), [] as Array[String], "Nothing should be offered during play.")
	# And while it is paused they offer only "End the paused match"
	phones[1].close()
	table.tick()
	controls.update_for(table.coordinator.lobby_summary())
	assert_eq(controls.controls_shown(), ["End the paused match"] as Array[String], "Only ending should be offered while paused.")
	# And once it has finished they offer only "New lobby"
	var finished: ScriptedTableMatch = ScriptedTableMatch.new()
	while finished.answer_once():
		pass
	controls.update_for(finished.table.coordinator.lobby_summary())
	assert_eq(controls.controls_shown(), ["New lobby"] as Array[String], "Only a new lobby should be offered after the match.")
