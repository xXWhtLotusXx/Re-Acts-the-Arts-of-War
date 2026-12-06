extends GutTest

## Requirements for the messages between the table and the phones (step 3.1).


# Requirement: every kind of message survives encoding and decoding unchanged,
# stamped with this build's protocol version.
func test_every_message_kind_round_trips() -> void:
	# Given one message of each kind with a typical payload (for example a JOIN
	#   {"code": "4821", "session_token": "session-token"}, a VIEW_UPDATE with a
	#   real GameView's visible_state, an ANSWER {"choice_id": 7, "option_index": 2})
	# When each is encoded by the VariantMessageCodec and decoded again
	# Then each comes back with the same kind, payload and protocol version
	#   (ProtocolMessage.PROTOCOL_VERSION)
	# And encoding the same message twice gives the same bytes
	fail_test("not implemented: step 3.1")


# Requirement: bytes that aren't one of our messages decode to nothing, never
# to a crash or an object (a hostile phone must not make the table run code),
# and junk is refused without filling the log.
func test_bad_bytes_decode_to_nothing() -> void:
	# Given empty bytes, random bytes, an encoded integer, an encoded array, a
	#   dictionary missing "kind", a dictionary with an unknown kind number, a
	#   message with trailing bytes, and a dictionary holding an Object
	# When each is decoded
	# Then each gives null, and no object is created
	# And only the dictionary holding an Object reaches Godot's decoder, which
	#   logs its one refusal (asserted as an expected error); the rest log
	#   nothing
	fail_test("not implemented: step 3.1")


# Requirement: a message from a different protocol version is still read, with
# its own version kept, so the table can refuse it politely.
func test_a_message_from_another_version_keeps_its_version() -> void:
	# Given a JOIN dictionary written with protocol_version PROTOCOL_VERSION + 1
	# When it is decoded
	# Then it is a JOIN whose protocol_version is PROTOCOL_VERSION + 1
	fail_test("not implemented: step 3.1")


# Requirement: message kind numbers, rejection numbers and the JOIN messages
# never change between protocol versions, so a phone and a table of different
# versions still understand the polite refusal.
func test_join_and_its_refusal_read_the_same_in_every_version() -> void:
	# Given the Kind and JoinRejection enums
	# Then JOIN is 0, JOIN_ACCEPTED 1, JOIN_REJECTED 2 and REJOIN 3, and
	#   WRONG_CODE is 0, VERSION_MISMATCH 1, TABLE_FULL 2, UNKNOWN_SEAT_TOKEN 3
	#   and WRONG_SESSION 4
	# And a JOIN's payload keys are exactly "code" and "session_token", and a
	#   JOIN_REJECTED's exactly "reason"
	fail_test("not implemented: step 3.1")


# Requirement: a message whose payload doesn't match its kind is refused, so a
# hostile phone can't crash the table with a missing or mistyped field.
func test_payloads_that_dont_match_their_kind_are_refused() -> void:
	# Given, in this protocol version: a JOIN with no "code"; a JOIN whose code
	#   is the integer 4821; an ANSWER with an extra "player" key; an ANSWER
	#   whose option_index is a String; a CHOOSE_ARTIST whose artist_id is a
	#   String instead of a StringName; and a VIEW_UPDATE whose view isn't a
	#   Dictionary
	# When each is read with ProtocolMessage.from_dict
	# Then each gives null
	# But the same JOIN with no "session_token" from protocol version
	#   PROTOCOL_VERSION + 1 is still read (only its String "code" is checked),
	#   so the table can refuse it politely
	fail_test("not implemented: step 3.1")
