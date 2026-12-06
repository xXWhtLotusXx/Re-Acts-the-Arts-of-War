extends GutTest

## Requirements for the table's MatchCoordinator, with in-memory phones (step
## 3.2). The real cards are used: the Calligrapher and the Dancer.


# Requirement: only a phone presenting the table's code, in this protocol
# version, while a seat is free, is seated ("Only connections presenting the
# code are accepted").
func test_only_the_right_code_and_version_are_seated() -> void:
	# Given an open table with the ticket ("4821", "session-token")
	# When phones JOIN with the code "1234", with "4821" but another session
	#   token, and with "4821" in protocol version PROTOCOL_VERSION + 1
	# Then they get JOIN_REJECTED with WRONG_CODE, WRONG_SESSION and
	#   VERSION_MISMATCH, and each connection is closed
	# And a phone whose first message isn't JOIN or REJOIN, and one that sends
	#   nothing for JOIN_WITHIN_MILLISECONDS, are closed
	# And when two phones JOIN properly, they get seats 0 and 1, each with its
	#   own seat token, and a third proper JOIN gets TABLE_FULL
	fail_test("not implemented: step 3.2")


# Requirement: hostile bytes or payloads from a phone never crash the table.
func test_hostile_input_closes_the_phone_and_harms_nothing() -> void:
	# Given an open table with one seated phone and a waiting connection
	# When they send bytes that don't decode, a JOIN with no code, and an ANSWER
	#   whose option_index is a String
	# Then each sender is closed (or its message dropped), no script error is
	#   logged, and the other seat is unaffected
	fail_test("not implemented: step 3.2")


# Requirement: the match starts once both seats are present and have chosen
# different Artists from the catalog.
func test_the_match_starts_when_both_seats_choose_an_artist() -> void:
	# Given two seated phones
	# When the first chooses the Calligrapher
	# Then both get a LOBBY_UPDATE showing it, and no match has started
	# And when the second chooses an Artist not in the catalog, or the
	#   Calligrapher too, it gets ARTIST_REFUSED and stays seated
	# And when it chooses the Dancer, the match starts: the stage is PLAYING and
	#   the session's setup pairs the Calligrapher (Player 1) with the Dancer
	fail_test("not implemented: step 3.2")


# Requirement: a phone that drops in the lobby gives up its seat.
func test_a_lobby_drop_frees_the_seat() -> void:
	# Given two seated phones, the first having chosen the Calligrapher
	# When the first phone's connection closes (or it goes silent for
	#   SILENCE_LIMIT_MILLISECONDS)
	# Then the second phone gets a LOBBY_UPDATE showing seat 0 free and no
	#   choice, and no match starts when the second chooses
	# And a new phone joining is seated in seat 0
	fail_test("not implemented: step 3.2")


# Requirement: after every step each phone gets exactly its own view and its
# events as it may see them, and the table gets the table's.
func test_each_phone_gets_only_its_own_view_and_events() -> void:
	# Given a started match
	# When each step is played by the scripted answers through the phones
	# Then after each step Player 1's phone's last VIEW_UPDATE equals
	#   view_for(Player 1), Player 2's equals view_for(Player 2), and the
	#   table_view equals view_for(TABLE)
	# And each phone's EVENT_BATCH holds the step's events as_seen_by its player
	fail_test("not implemented: step 3.2")


# Requirement (vetting rule V22): what a phone, and the shared table screen,
# receive depends only on what they may see. Two matches that differ only in
# Player 2's hidden information (hand and deck order) send byte-identical
# streams to Player 1's phone, and identical table views and events.
func test_hidden_information_never_reaches_the_other_phone_or_the_table() -> void:
	# Given two tables, each with two in-memory phones, playing the same match
	#   except that Player 2's hand and deck differ in hidden ways (same sizes,
	#   different cards and order)
	# When both are played for several turns in which Player 2 only passes (so
	#   nothing Player 2 holds is revealed)
	# Then the bytes Player 1's phone received are identical in both, and so are
	#   the table views and table events after every step
	# And the bytes Player 2's phone received differ (so the test can see a
	#   difference when there is one)
	fail_test("not implemented: step 3.2")


# Requirement: a command's player comes from the connection, not the message,
# so a phone can't answer for the other seat.
func test_a_phone_cannot_answer_for_the_other_seat() -> void:
	# Given a started match where Player 1 must answer
	# When Player 2's phone sends an ANSWER for that question
	# Then Player 2's phone gets ANSWER_REJECTED (WRONG_PLAYER), Player 1's phone
	#   gets nothing new, and the match state is unchanged
	# (A payload claiming "player": 0 can't even be read: see test_messages.)
	fail_test("not implemented: step 3.2")


# Requirement: a rejected answer changes nothing and is reported only to the
# phone that sent it.
func test_rejected_answers_change_nothing() -> void:
	# Given a started match where Player 1 must answer
	# When Player 1's phone answers an old choice id, then an option index past
	#   the end
	# Then it gets ANSWER_REJECTED with STALE_CHOICE, then OPTION_OUT_OF_RANGE,
	#   the other phone gets nothing, and the state's fingerprint is unchanged
	# And a proper answer afterwards is applied
	fail_test("not implemented: step 3.2")


# Requirement: once the match is over, answers are refused and drops change
# nothing.
func test_after_the_match_ends_answers_are_refused() -> void:
	# Given a match played to its end
	# Then the stage is FINISHED
	# And an answer from either phone gets ANSWER_REJECTED (GAME_ALREADY_OVER)
	# And a phone dropping doesn't pause anything
	fail_test("not implemented: step 3.2")
