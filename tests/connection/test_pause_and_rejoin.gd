extends GutTest

## Requirements for a phone dropping and coming back (step 3.3), with in-memory
## phones and the real cards.


# Requirement: when a seated phone drops, or goes silent, the match pauses and
# everyone is told.
func test_a_drop_pauses_the_match() -> void:
	# Given a started match
	# When Player 2's phone's connection closes
	# Then the stage is PAUSED and Player 1's phone gets PAUSED (absent seats
	#   [1])
	# And an answer Player 1 sends meanwhile is not applied yet
	# And the same happens when a phone's connection stays open but it sends
	#   nothing (not even STILL_HERE) for SILENCE_LIMIT_MILLISECONDS
	fail_test("not implemented: step 3.3")


# Requirement: when both phones drop, the pause names both seats, and play
# resumes only when both are back.
func test_both_phones_dropping() -> void:
	# Given a started match
	# When both phones' connections close
	# Then the stage is PAUSED with absent seats [0, 1] in the pause notice the
	#   first rejoining phone gets
	# And after one rejoins the match stays paused; after both, it resumes
	fail_test("not implemented: step 3.3")


# Requirement: a phone rejoins its seat with its seat token, sees the current
# position at once, and play resumes; answers sent during the pause then apply.
func test_rejoining_restores_the_seat_and_resumes() -> void:
	# Given the paused match from a drop by Player 2, with Player 1's answer
	#   waiting
	# When a new connection sends REJOIN with the session token and Player 2's
	#   seat token
	# Then it gets JOIN_ACCEPTED (seat 1, the same token) and a VIEW_UPDATE equal
	#   to view_for(Player 2)
	# And both phones get RESUMED, the stage is PLAYING, and Player 1's waiting
	#   answer is then applied
	fail_test("not implemented: step 3.3")


# Requirement: a rejoin on a new connection replaces the old one, even when the
# old one still looks open (the phone has left it).
func test_rejoining_replaces_a_connection_that_still_looks_open() -> void:
	# Given a started match
	# When Player 2's phone sends REJOIN on a new connection while its old one is
	#   still open
	# Then the old connection is closed, the new one is seated, and the match
	#   doesn't pause
	fail_test("not implemented: step 3.3")


# Requirement: rejoining while your own question is open lets you answer it.
func test_rejoining_while_your_question_is_open() -> void:
	# Given a match where Player 2 must answer, and Player 2's phone drops
	# When it rejoins
	# Then its VIEW_UPDATE holds the open question with its options
	# And answering it then is applied
	fail_test("not implemented: step 3.3")


# Requirement: an answer resent after rejoining, for a question already
# answered, is harmless.
func test_a_duplicate_answer_after_rejoining_is_rejected_harmlessly() -> void:
	# Given Player 1 answered a question, then dropped and rejoined
	# When the phone sends the same answer again
	# Then it gets ANSWER_REJECTED (STALE_CHOICE) and the state is unchanged
	fail_test("not implemented: step 3.3")


# Requirement: only a real seat token, for this table and this protocol
# version, rejoins; a rejoin needs no password, even in a private lobby.
func test_a_bad_rejoin_is_refused() -> void:
	# Given a paused match from a private lobby
	# When connections send REJOIN with the right session token but the seat
	#   token "5ea799", with a real seat token but another table's session token,
	#   and with a real seat token in protocol version PROTOCOL_VERSION + 1
	# Then they get JOIN_REJECTED with UNKNOWN_SEAT_TOKEN, WRONG_SESSION and
	#   VERSION_MISMATCH, each is closed, and the match stays paused
	# And a REJOIN with the right tokens is accepted without any password
	fail_test("not implemented: step 3.3")
