extends GutTest

## Requirements for the table's MatchCoordinator, with in-memory phones (step
## 3.2). The real cards are used: the Calligrapher and the Dancer.


# Requirement: the first phone to join creates the lobby, choosing public or
# private and, for private, a password; the table checks the settings.
func test_the_first_phone_creates_the_lobby() -> void:
	# Given an open table, waiting for a creator, advertised as such
	# When a phone JOINs with the table's session token
	# Then it gets JOIN_ACCEPTED (seat 0, creates_lobby true) and the stage is
	#   CREATING
	# And a second phone joining now gets JOIN_REJECTED (LOBBY_NOT_READY)
	# And CREATE_LOBBY with an empty name, a 25-character name, PRIVATE with a
	#   3-character password, or PUBLIC with a password each get
	#   LOBBY_SETTINGS_REFUSED with the matching problem
	# And CREATE_LOBBY "Friday Night", PRIVATE, "open sesame" creates the lobby:
	#   the stage is LOBBY, the creator gets LOBBY_UPDATE (name, PRIVATE, no
	#   password in it), and the table advertises "Friday Night", PRIVATE, 1 seat
	#   free
	fail_test("not implemented: step 3.2")


# Requirement: a private lobby needs its password; a public one doesn't; and a
# password can't be guessed by trying many quickly.
func test_joining_a_private_lobby_needs_its_password() -> void:
	# Given the private lobby above
	# When a phone JOINs with the password "open sesame?"
	# Then it gets JOIN_REJECTED (WRONG_PASSWORD) and is closed
	# And after WRONG_PASSWORDS_ALLOWED wrong passwords in a row, even the right
	#   one gets TOO_MANY_ATTEMPTS until LOCKED_OUT_MILLISECONDS have passed
	# And then "open sesame" seats it in seat 1 (creates_lobby false)
	# And for a public lobby, a JOIN with any password, or none, is seated
	fail_test("not implemented: step 3.2")


# Requirement: only phones for this table, in this protocol version, while a
# seat is free, are seated.
func test_only_this_tables_phones_in_this_version_are_seated() -> void:
	# Given a lobby with one seat taken
	# When phones JOIN with another table's session token, and in protocol
	#   version PROTOCOL_VERSION + 1
	# Then they get JOIN_REJECTED with WRONG_SESSION and VERSION_MISMATCH, and
	#   each connection is closed
	# And a phone whose first message isn't JOIN or REJOIN, and one that sends
	#   nothing for JOIN_WITHIN_MILLISECONDS, are closed
	# And once both seats are taken, a third proper JOIN gets TABLE_FULL
	fail_test("not implemented: step 3.2")


# Requirement: hostile bytes or payloads from a phone never crash the table.
func test_hostile_input_closes_the_phone_and_harms_nothing() -> void:
	# Given an open table with one seated phone and a waiting connection
	# When they send bytes that don't decode, a JOIN with no session token, and
	#   an ANSWER whose option_index is a String
	# Then each sender is closed (or its message dropped), no script error is
	#   logged, and the other seat is unaffected
	fail_test("not implemented: step 3.2")


# Requirement: the match starts once both seats are present and have chosen
# different Artists from the catalog.
func test_the_match_starts_when_both_seats_choose_an_artist() -> void:
	# Given a lobby with two seated phones
	# When the first chooses the Calligrapher
	# Then both get a LOBBY_UPDATE showing it, and no match has started
	# And when the second chooses an Artist not in the catalog, or the
	#   Calligrapher too, it gets ARTIST_REFUSED and stays seated
	# And when it chooses the Dancer, the match starts: the stage is PLAYING,
	#   the session's setup pairs the Calligrapher (Player 1) with the Dancer, and
	#   the table advertises no free seat
	fail_test("not implemented: step 3.2")


# Requirement: a phone that drops in the lobby gives up its seat; a lobby with
# nobody left in it is gone.
func test_a_lobby_drop_frees_the_seat() -> void:
	# Given a public lobby with two seated phones, the first (the creator) having
	#   chosen the Calligrapher
	# When the first phone's connection closes (or it goes silent for
	#   SILENCE_LIMIT_MILLISECONDS)
	# Then the second phone gets a LOBBY_UPDATE showing seat 0 free and no
	#   choice, the lobby keeps its name and visibility, and no match starts when
	#   the second chooses
	# And a new phone joining is seated in seat 0
	# And when both phones have left, the table is WAITING_FOR_CREATOR again and
	#   advertised as such
	# And a creator dropping before creating the lobby also puts the table back
	#   to WAITING_FOR_CREATOR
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
