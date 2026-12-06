class_name ProtocolMessage
extends RefCounted

## One message between the table and a phone. Plain data: a kind, the protocol
## version it was written in, and a payload of plain values (no objects, no
## network details, vetting rule V23). The payload's keys and types for each
## kind are listed beside it, and from_dict refuses any message whose payload
## doesn't match: a hostile phone can't crash the table with a bad payload.
##
## A phone waits for JOIN_ACCEPTED before sending anything else; whatever it
## sends earlier is dropped.

## Raised whenever a message's meaning or payload changes; a phone and a table
## with different versions refuse to play together, politely.
const PROTOCOL_VERSION: int = 1
## A phone sends STILL_HERE this often; a phone silent for longer than the
## limit counts as dropped.
const STILL_HERE_EVERY_MILLISECONDS: int = 2000
const SILENCE_LIMIT_MILLISECONDS: int = 6000

## Every kind keeps its number forever once this protocol ships: append new
## kinds, never renumber or reuse one. JOIN and JOIN_REJECTED especially: they
## must read the same in every version, or the version-mismatch refusal can't be
## understood.
enum Kind {
	## Phone to table: {"session_token": String, "password": String ("" unless
	## joining a private lobby)}.
	JOIN = 0,
	## Table to phone: {"seat": int, "seat_token": String, "creates_lobby":
	## bool}. The first phone to join creates the lobby (CREATE_LOBBY).
	JOIN_ACCEPTED = 1,
	## Table to phone: {"reason": JoinRejection}. The table then closes.
	JOIN_REJECTED = 2,
	## Phone to table, on a new connection after a drop: {"session_token":
	## String, "seat_token": String}. (The seat token is enough: no password.)
	REJOIN = 3,
	## Creator to table: {"lobby_name": String, "visibility":
	## LobbyListing.Visibility (PUBLIC or PRIVATE), "password": String ("" for a
	## public lobby; any text from SHORTEST_PASSWORD to LONGEST_PASSWORD
	## characters for a private one)}.
	CREATE_LOBBY = 4,
	## Table to the creator: {"problem": LobbySettingsProblem}. The creator may
	## send CREATE_LOBBY again.
	LOBBY_SETTINGS_REFUSED = 5,
	## Phone to table, in the lobby: {"artist_id": StringName}. (Choosing the
	## computer opponent and its difficulty arrives with pull request 6.)
	CHOOSE_ARTIST = 6,
	## Table to phone: {"artist_id": StringName}, when that Artist can't be
	## chosen: unknown, or already chosen by the other seat (mirror matches
	## aren't supported yet). The phone stays seated.
	ARTIST_REFUSED = 7,
	## Table to phone: {"lobby_name": String, "visibility":
	## LobbyListing.Visibility, "seats_present": Array[bool], "artists_chosen":
	## Array[StringName] (&"" for none)}, whenever the lobby changes. Never the
	## password.
	LOBBY_UPDATE = 8,
	## Table to phone: {"view": Dictionary (GameView.visible_state)}. The pending
	## question travels inside it: view_for shows its options only to the seat
	## answering, so there is no separate question message.
	VIEW_UPDATE = 9,
	## Table to phone: {"events": Array[Dictionary] (GameEvent.to_dict() of each
	## event as this seat may see it)}.
	EVENT_BATCH = 10,
	## Phone to table: {"choice_id": int, "option_index": int}. No player: the
	## table takes the player from the connection.
	ANSWER = 11,
	## Table to phone: {"choice_id": int, "reason": StepResult.Rejection}.
	ANSWER_REJECTED = 12,
	## Table to every present phone: {"absent_seats": Array[int]}. Answers wait.
	PAUSED = 13,
	## Table to every phone: {}.
	RESUMED = 14,
	## Phone to table, every STILL_HERE_EVERY_MILLISECONDS: {}. A phone silent
	## for SILENCE_LIMIT_MILLISECONDS counts as dropped, even if its connection
	## still looks open (a phone that left the Wi-Fi or was put to sleep can
	## leave a half-open connection for minutes).
	STILL_HERE = 15,
	## Table to every present phone: {}. The host at the table ended a paused
	## match (step 4.6): no winner, and the table is back in the lobby, where
	## LOBBY_UPDATE follows.
	MATCH_ENDED_BY_TABLE = 16,
}

## Why a join or rejoin was refused. Numbers fixed forever, as for Kind.
enum JoinRejection {
	## The session token isn't this table's.
	WRONG_SESSION = 0,
	VERSION_MISMATCH = 1,
	TABLE_FULL = 2,
	UNKNOWN_SEAT_TOKEN = 3,
	WRONG_PASSWORD = 4,
	## Too many wrong passwords lately; try again in a minute.
	TOO_MANY_ATTEMPTS = 5,
	## The first phone hasn't created the lobby yet.
	LOBBY_NOT_READY = 6,
	## The host at the table removed this phone's seat, or started a new lobby
	## (step 4.6). Sent to a seated phone too, which is then closed.
	REMOVED_BY_TABLE = 7,
}

## Why a CREATE_LOBBY was refused. Numbers fixed forever, as for Kind.
enum LobbySettingsProblem {
	## The settings are good (never sent in LOBBY_SETTINGS_REFUSED).
	NONE = 3,
	## Empty, or longer than LobbyListing.LONGEST_LOBBY_NAME characters.
	BAD_NAME = 0,
	## A private lobby's password outside the allowed length, or a public
	## lobby given one.
	BAD_PASSWORD = 1,
	## Visibility other than PUBLIC or PRIVATE.
	BAD_VISIBILITY = 2,
}

## The exact keys of each kind's payload and the type of each value: a Variant
## type, or [TYPE_ARRAY, element type] for an array whose every element must be
## of that type.
const PAYLOAD_SHAPES: Dictionary = {
	Kind.JOIN: {"session_token": TYPE_STRING, "password": TYPE_STRING},
	Kind.JOIN_ACCEPTED: {"seat": TYPE_INT, "seat_token": TYPE_STRING, "creates_lobby": TYPE_BOOL},
	Kind.JOIN_REJECTED: {"reason": TYPE_INT},
	Kind.REJOIN: {"session_token": TYPE_STRING, "seat_token": TYPE_STRING},
	Kind.CREATE_LOBBY: {"lobby_name": TYPE_STRING, "visibility": TYPE_INT, "password": TYPE_STRING},
	Kind.LOBBY_SETTINGS_REFUSED: {"problem": TYPE_INT},
	Kind.CHOOSE_ARTIST: {"artist_id": TYPE_STRING_NAME},
	Kind.ARTIST_REFUSED: {"artist_id": TYPE_STRING_NAME},
	Kind.LOBBY_UPDATE: {
		"lobby_name": TYPE_STRING,
		"visibility": TYPE_INT,
		"seats_present": [TYPE_ARRAY, TYPE_BOOL],
		"artists_chosen": [TYPE_ARRAY, TYPE_STRING_NAME],
	},
	Kind.VIEW_UPDATE: {"view": TYPE_DICTIONARY},
	Kind.EVENT_BATCH: {"events": [TYPE_ARRAY, TYPE_DICTIONARY]},
	Kind.ANSWER: {"choice_id": TYPE_INT, "option_index": TYPE_INT},
	Kind.ANSWER_REJECTED: {"choice_id": TYPE_INT, "reason": TYPE_INT},
	Kind.PAUSED: {"absent_seats": [TYPE_ARRAY, TYPE_INT]},
	Kind.RESUMED: {},
	Kind.STILL_HERE: {},
	Kind.MATCH_ENDED_BY_TABLE: {},
}
## What is checked of a message from another protocol version: only what a
## version-mismatch refusal needs on each side.
const OTHER_VERSION_SHAPES: Dictionary = {
	Kind.JOIN: {"session_token": TYPE_STRING},
	Kind.REJOIN: {"session_token": TYPE_STRING},
	Kind.JOIN_REJECTED: {"reason": TYPE_INT},
}

var kind: Kind
var protocol_version: int
var payload: Dictionary


func _init(message_kind: Kind, message_payload: Dictionary) -> void:
	# Plain-English implementation:
	# 1. Keep the kind and a deep copy of the payload, stamped with this build's
	#    PROTOCOL_VERSION.
	kind = message_kind
	payload = message_payload.duplicate(true)
	protocol_version = PROTOCOL_VERSION


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return {"kind", "payload", "protocol_version"}, keys sorted at every
	#    level (KeyOrder), so the same message always encodes to the same bytes.
	return KeyOrder.sorted_copy({
		"kind": kind,
		"payload": payload,
		"protocol_version": protocol_version,
	})


## Null when `data` isn't a message this build can trust: a missing or mistyped
## field, an unknown kind, or (in this protocol version) a payload whose keys
## and value types aren't exactly those listed for its kind. A message from a
## different protocol_version is read only for JOIN, REJOIN (a String
## "session_token") and JOIN_REJECTED (an int "reason"), with only those keys
## checked, so the two sides can still tell each other the versions differ.
static func from_dict(data: Dictionary) -> ProtocolMessage:
	# Plain-English implementation:
	# 1. Check "kind" is an int naming a Kind, "protocol_version" an int, and
	#    "payload" a Dictionary; otherwise return null.
	# 2. Build the message and set its protocol_version from `data` (not this
	#    build's).
	# 3. Return it if its payload can be trusted: in this protocol version,
	#    exactly the keys listed for its kind, each of the listed type (arrays
	#    element by element, StringName only as StringName); in another version,
	#    only JOIN, REJOIN and JOIN_REJECTED with the keys in
	#    OTHER_VERSION_SHAPES (extra keys allowed). Otherwise return null.
	var fields_have_their_types: bool = (typeof(data.get("kind")) == TYPE_INT
			and typeof(data.get("protocol_version")) == TYPE_INT
			and typeof(data.get("payload")) == TYPE_DICTIONARY)
	if not fields_have_their_types:
		return null
	if not Kind.values().has(data["kind"]):
		return null
	var message: ProtocolMessage = ProtocolMessage.new(data["kind"], data["payload"])
	message.protocol_version = data["protocol_version"]
	return message if message._has_a_trusted_payload() else null


## Whether this message's payload may be trusted: in this protocol version,
## exactly its kind's shape; in another, one of the kinds in
## OTHER_VERSION_SHAPES with at least those keys.
func _has_a_trusted_payload() -> bool:
	# Plain-English implementation:
	# 1. This version: the payload must have as many keys as the kind's shape and
	#    fit it.
	# 2. Another version: the kind must be in OTHER_VERSION_SHAPES and the
	#    payload must fit that shape.
	if protocol_version == PROTOCOL_VERSION:
		var shape: Dictionary = PAYLOAD_SHAPES[kind]
		return payload.size() == shape.size() and _fits(shape)
	return OTHER_VERSION_SHAPES.has(kind) and _fits(OTHER_VERSION_SHAPES[kind])


## Whether every key of `shape` is in the payload with a value of its type.
func _fits(shape: Dictionary) -> bool:
	# Plain-English implementation:
	# 1. For each key of the shape: it must be in the payload.
	# 2. A plain type must equal the value's type; [TYPE_ARRAY, element type]
	#    needs an Array whose every element has that type.
	# 3. Return true when every key fits.
	for key: String in shape:
		if not payload.has(key):
			return false
		var expected: Variant = shape[key]
		var value: Variant = payload[key]
		if expected is Array:
			if typeof(value) != TYPE_ARRAY:
				return false
			for element: Variant in value:
				if typeof(element) != expected[1]:
					return false
		elif typeof(value) != expected:
			return false
	return true
