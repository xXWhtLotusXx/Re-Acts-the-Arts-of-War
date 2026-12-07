extends GutTest

## Requirements for the messages between the table and the phones (step 3.1).

var _codec: MessageCodec = VariantMessageCodec.new()
var _examples: StateExamples = StateExamples.new()


# Requirement: every kind of message survives encoding and decoding unchanged,
# stamped with this build's protocol version.
func test_every_message_kind_round_trips() -> void:
	# Given one message of each kind with a typical payload (for example a JOIN
	#   {"session_token": "5e55a1", "password": "open sesame"}, a VIEW_UPDATE
	#   with a real GameView's visible_state, an ANSWER {"choice_id": 7,
	#   "option_index": 2})
	var messages: Array[ProtocolMessage] = _one_message_of_each_kind()
	assert_eq(messages.size(), ProtocolMessage.Kind.size(), "The test should cover every kind.")
	for message: ProtocolMessage in messages:
		# When each is encoded by the VariantMessageCodec and decoded again
		var bytes: PackedByteArray = _codec.encode(message)
		var decoded: ProtocolMessage = _codec.decode(bytes)
		# Then each comes back with the same kind, payload and protocol version
		#   (ProtocolMessage.PROTOCOL_VERSION)
		var kind_name: String = ProtocolMessage.Kind.keys()[message.kind]
		assert_not_null(decoded, "%s should decode." % kind_name)
		if decoded == null:
			continue
		assert_eq(decoded.kind, message.kind, "%s should keep its kind." % kind_name)
		assert_eq(decoded.protocol_version, ProtocolMessage.PROTOCOL_VERSION, "%s should carry this version." % kind_name)
		assert_eq(var_to_str(decoded.payload), var_to_str(message.payload), "%s should keep its payload exactly, types included." % kind_name)
		# And encoding the same message twice gives the same bytes
		assert_eq(_codec.encode(message), bytes, "%s should always encode to the same bytes." % kind_name)


# Requirement: bytes that aren't one of our messages decode to nothing, never
# to a crash or an object (a hostile phone must not make the table run code),
# and junk is refused without filling the log.
func test_bad_bytes_decode_to_nothing() -> void:
	# Given empty bytes, random bytes, an encoded integer, an encoded array, a
	#   dictionary missing "kind", a dictionary with an unknown kind number, a
	#   message with trailing bytes, and a dictionary holding an Object
	var good: PackedByteArray = _codec.encode(ProtocolMessage.new(ProtocolMessage.Kind.STILL_HERE, {}))
	var trailing: PackedByteArray = good.duplicate()
	trailing.append_array(PackedByteArray([1, 2, 3, 4]))
	var quiet_junk: Array[PackedByteArray] = [
		PackedByteArray(),
		PackedByteArray([7, 200, 3, 9, 255, 1, 0, 42, 13]),
		var_to_bytes(4821),
		var_to_bytes([1, 2, 3]),
		var_to_bytes({"protocol_version": ProtocolMessage.PROTOCOL_VERSION, "payload": {}}),
		var_to_bytes({"kind": 999, "protocol_version": ProtocolMessage.PROTOCOL_VERSION, "payload": {}}),
		trailing,
	]
	# When each is decoded
	# Then each gives null
	for junk_index: int in range(quiet_junk.size()):
		assert_null(_codec.decode(quiet_junk[junk_index]), "Junk %d should decode to nothing." % junk_index)
	# And the dictionary holding an Object decodes to nothing, no object is
	#   created, and Godot's decoder logs its one refusal (the rest log nothing)
	var hiding_an_object: PackedByteArray = var_to_bytes_with_objects({
		"kind": ProtocolMessage.Kind.STILL_HERE,
		"protocol_version": ProtocolMessage.PROTOCOL_VERSION,
		"payload": {"hidden": RefCounted.new()},
	})
	assert_null(_codec.decode(hiding_an_object), "A message hiding an object should decode to nothing.")
	assert_engine_error("ERR_UNAUTHORIZED", "Godot should refuse to decode the object.")
	# (and reports one failure for each of the two dictionaries it was nested in)
	assert_engine_error("err != OK", "Godot should report the payload it couldn't decode.")
	assert_engine_error("err != OK", "Godot should report the message it couldn't decode.")


# Requirement: a message from a different protocol version is still read, with
# its own version kept, so the table can refuse it politely.
func test_a_message_from_another_version_keeps_its_version() -> void:
	# Given a JOIN dictionary written with protocol_version PROTOCOL_VERSION + 1
	var newer: Dictionary = {
		"kind": ProtocolMessage.Kind.JOIN,
		"protocol_version": ProtocolMessage.PROTOCOL_VERSION + 1,
		"payload": {"session_token": "5e55a1", "password": "", "something_new": true},
	}
	# When it is decoded
	var decoded: ProtocolMessage = _codec.decode(var_to_bytes(newer))
	# Then it is a JOIN whose protocol_version is PROTOCOL_VERSION + 1
	assert_not_null(decoded, "A newer JOIN should still be read.")
	if decoded == null:
		return
	assert_eq(decoded.kind, ProtocolMessage.Kind.JOIN, "It should still be a JOIN.")
	assert_eq(decoded.protocol_version, ProtocolMessage.PROTOCOL_VERSION + 1, "It should keep its own version.")
	# But another kind from another version, such as an ANSWER, isn't read
	newer["kind"] = ProtocolMessage.Kind.ANSWER
	assert_null(_codec.decode(var_to_bytes(newer)), "Only the joining messages are read across versions.")


# Requirement: message kind numbers, rejection numbers and the JOIN messages
# never change between protocol versions, so a phone and a table of different
# versions still understand the polite refusal.
func test_join_and_its_refusal_read_the_same_in_every_version() -> void:
	# Given the Kind and JoinRejection enums
	# Then JOIN is 0, JOIN_ACCEPTED 1, JOIN_REJECTED 2 and REJOIN 3, and
	#   WRONG_SESSION is 0 and VERSION_MISMATCH 1
	assert_eq([ProtocolMessage.Kind.JOIN, ProtocolMessage.Kind.JOIN_ACCEPTED, ProtocolMessage.Kind.JOIN_REJECTED, ProtocolMessage.Kind.REJOIN], [0, 1, 2, 3],
			"The joining messages' numbers must never change.")
	assert_eq([ProtocolMessage.JoinRejection.WRONG_SESSION, ProtocolMessage.JoinRejection.VERSION_MISMATCH], [0, 1],
			"The version refusal's number must never change.")
	# And a JOIN's payload keys are exactly "session_token" and "password", and
	#   a JOIN_REJECTED's exactly "reason"
	assert_eq(_sorted_keys(ProtocolMessage.PAYLOAD_SHAPES[ProtocolMessage.Kind.JOIN]), ["password", "session_token"], "A JOIN's keys must never change.")
	assert_eq(_sorted_keys(ProtocolMessage.PAYLOAD_SHAPES[ProtocolMessage.Kind.JOIN_REJECTED]), ["reason"], "A JOIN_REJECTED's keys must never change.")


# Requirement: a message whose payload doesn't match its kind is refused, so a
# hostile phone can't crash the table with a missing or mistyped field.
func test_payloads_that_dont_match_their_kind_are_refused() -> void:
	# Given, in this protocol version: a JOIN with no "password"; a JOIN whose
	#   session token is an integer; an ANSWER with an extra "player" key; an
	#   ANSWER whose option_index is a String; a CHOOSE_ARTIST whose artist_id is
	#   a String instead of a StringName; a LOBBY_UPDATE whose seats_present
	#   holds a number; and a VIEW_UPDATE whose view isn't a Dictionary
	var mismatched: Array[Dictionary] = [
		_message_dict(ProtocolMessage.Kind.JOIN, {"session_token": "5e55a1"}),
		_message_dict(ProtocolMessage.Kind.JOIN, {"session_token": 5551, "password": ""}),
		_message_dict(ProtocolMessage.Kind.ANSWER, {"choice_id": 7, "option_index": 2, "player": 0}),
		_message_dict(ProtocolMessage.Kind.ANSWER, {"choice_id": 7, "option_index": "2"}),
		_message_dict(ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": "dancer"}),
		_message_dict(ProtocolMessage.Kind.LOBBY_UPDATE, {"lobby_name": "x", "visibility": 1, "seats_present": [true, 1], "artists_chosen": []}),
		_message_dict(ProtocolMessage.Kind.VIEW_UPDATE, {"view": [1, 2]}),
	]
	# When each is read with ProtocolMessage.from_dict
	# Then each gives null
	for mismatched_index: int in range(mismatched.size()):
		assert_null(ProtocolMessage.from_dict(mismatched[mismatched_index]), "Mismatched payload %d should be refused." % mismatched_index)
	# But a JOIN with no "password" from protocol version PROTOCOL_VERSION + 1
	#   is still read (only its String "session_token" is checked), so the table
	#   can refuse it politely
	var newer_join: Dictionary = _message_dict(ProtocolMessage.Kind.JOIN, {"session_token": "5e55a1"})
	newer_join["protocol_version"] = ProtocolMessage.PROTOCOL_VERSION + 1
	assert_not_null(ProtocolMessage.from_dict(newer_join), "A newer JOIN should be read so it can be refused politely.")


# --- Helpers ---

func _one_message_of_each_kind() -> Array[ProtocolMessage]:
	# Plain-English implementation:
	# 1. Build one message of every kind, in Kind order, each with a payload of
	#    its shape (the VIEW_UPDATE and EVENT_BATCH from a real mid-game state).
	var state: GameState = _examples.mid_game_state()
	var event: GameEvent = state.queued_triggers[0].event
	var payloads: Dictionary = {
		ProtocolMessage.Kind.JOIN: {"session_token": "5e55a1", "password": "open sesame"},
		ProtocolMessage.Kind.JOIN_ACCEPTED: {"seat": 1, "seat_token": "5ea71", "creates_lobby": false},
		ProtocolMessage.Kind.JOIN_REJECTED: {"reason": ProtocolMessage.JoinRejection.WRONG_PASSWORD},
		ProtocolMessage.Kind.REJOIN: {"session_token": "5e55a1", "seat_token": "5ea71"},
		ProtocolMessage.Kind.CREATE_LOBBY: {"lobby_name": "Friday Night", "visibility": LobbyListing.Visibility.PRIVATE, "password": "open sesame"},
		ProtocolMessage.Kind.LOBBY_SETTINGS_REFUSED: {"problem": ProtocolMessage.LobbySettingsProblem.BAD_PASSWORD},
		ProtocolMessage.Kind.CHOOSE_ARTIST: {"artist_id": &"dancer"},
		ProtocolMessage.Kind.ARTIST_REFUSED: {"artist_id": &"calligrapher"},
		ProtocolMessage.Kind.LOBBY_UPDATE: {"lobby_name": "Friday Night", "visibility": LobbyListing.Visibility.PRIVATE, "seats_present": [true, false], "artists_chosen": [&"calligrapher", &""]},
		ProtocolMessage.Kind.VIEW_UPDATE: {"view": state.view_for(0).visible_state},
		ProtocolMessage.Kind.EVENT_BATCH: {"events": [event.as_seen_by(0).to_dict()]},
		ProtocolMessage.Kind.ANSWER: {"choice_id": 7, "option_index": 2},
		ProtocolMessage.Kind.ANSWER_REJECTED: {"choice_id": 7, "reason": StepResult.Rejection.STALE_CHOICE},
		ProtocolMessage.Kind.PAUSED: {"absent_seats": [1]},
		ProtocolMessage.Kind.RESUMED: {},
		ProtocolMessage.Kind.STILL_HERE: {},
		ProtocolMessage.Kind.MATCH_ENDED_BY_TABLE: {},
	}
	var messages: Array[ProtocolMessage] = []
	for kind: ProtocolMessage.Kind in ProtocolMessage.Kind.values():
		messages.append(ProtocolMessage.new(kind, payloads[kind]))
	return messages


func _message_dict(kind: ProtocolMessage.Kind, payload: Dictionary) -> Dictionary:
	# Plain-English implementation:
	# 1. Return a message dictionary of this protocol version with that kind and
	#    payload.
	return {"kind": kind, "protocol_version": ProtocolMessage.PROTOCOL_VERSION, "payload": payload}


func _sorted_keys(dictionary: Dictionary) -> Array:
	# Plain-English implementation:
	# 1. Return the dictionary's keys, sorted.
	var keys: Array = dictionary.keys()
	keys.sort()
	return keys
