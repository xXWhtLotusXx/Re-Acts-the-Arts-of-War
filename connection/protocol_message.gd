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

## Every kind keeps its number forever: append new kinds, never renumber or
## reuse one. JOIN and JOIN_REJECTED especially: they must read the same in
## every version, or the version-mismatch refusal can't be understood.
enum Kind {
	## Phone to table: {"code": String, "session_token": String ("" when typed)}.
	JOIN = 0,
	## Table to phone: {"seat": int, "seat_token": String}.
	JOIN_ACCEPTED = 1,
	## Table to phone: {"reason": JoinRejection}. The table then closes.
	JOIN_REJECTED = 2,
	## Phone to table, on a new connection after a drop: {"code": String,
	## "seat_token": String}.
	REJOIN = 3,
	## Phone to table, in the lobby: {"artist_id": StringName}. (Choosing the
	## computer opponent and its difficulty arrives with pull request 6.)
	CHOOSE_ARTIST = 4,
	## Table to phone: {"artist_id": StringName}, when that Artist can't be
	## chosen: unknown, or already chosen by the other seat (mirror matches
	## aren't supported yet). The phone stays seated.
	ARTIST_REFUSED = 5,
	## Table to phone: {"seats_present": Array[bool], "artists_chosen":
	## Array[StringName] (&"" for none)}, whenever the lobby changes.
	LOBBY_UPDATE = 6,
	## Table to phone: {"view": Dictionary (GameView.visible_state)}. The pending
	## question travels inside it: view_for shows its options only to the seat
	## answering, so there is no separate question message.
	VIEW_UPDATE = 7,
	## Table to phone: {"events": Array[Dictionary] (GameEvent.to_dict() of each
	## event as this seat may see it)}.
	EVENT_BATCH = 8,
	## Phone to table: {"choice_id": int, "option_index": int}. No player: the
	## table takes the player from the connection.
	ANSWER = 9,
	## Table to phone: {"choice_id": int, "reason": StepResult.Rejection}.
	ANSWER_REJECTED = 10,
	## Table to every present phone: {"absent_seats": Array[int]}. Answers wait.
	PAUSED = 11,
	## Table to every phone: {}.
	RESUMED = 12,
	## Phone to table, every STILL_HERE_EVERY_MILLISECONDS: {}. A phone silent
	## for SILENCE_LIMIT_MILLISECONDS counts as dropped, even if its connection
	## still looks open (a phone that left the Wi-Fi or was put to sleep can
	## leave a half-open connection for minutes).
	STILL_HERE = 13,
}

## Why a join or rejoin was refused. Numbers fixed forever, as for Kind.
enum JoinRejection {
	WRONG_CODE = 0,
	VERSION_MISMATCH = 1,
	TABLE_FULL = 2,
	UNKNOWN_SEAT_TOKEN = 3,
	## The code was right but the QR's session token belongs to another table.
	WRONG_SESSION = 4,
}

var kind: Kind
var protocol_version: int
var payload: Dictionary


func _init(message_kind: Kind, message_payload: Dictionary) -> void:
	# Plain-English implementation:
	# 1. Keep the kind and a deep copy of the payload, stamped with this build's
	#    PROTOCOL_VERSION.
	assert(false, "not implemented: step 3.1")


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return {"kind", "payload", "protocol_version"}, keys sorted at every
	#    level (KeyOrder), so the same message always encodes to the same bytes.
	assert(false, "not implemented: step 3.1")
	return {}


## Null when `data` isn't a message this build can trust: a missing or mistyped
## field, an unknown kind, or (in this protocol version) a payload whose keys
## and value types aren't exactly those listed for its kind. A message from a
## different protocol_version is kept with only JOIN's and REJOIN's payload
## checked, so the table can answer it with VERSION_MISMATCH.
static func from_dict(data: Dictionary) -> ProtocolMessage:
	# Plain-English implementation:
	# 1. Check "kind" is an int naming a Kind, "protocol_version" an int, and
	#    "payload" a Dictionary; otherwise return null.
	# 2. For this protocol version, check the payload has exactly the keys listed
	#    for its kind, each of the listed type (arrays element by element,
	#    StringName accepted only as StringName); for another version, check only
	#    that JOIN and REJOIN hold a String "code". Otherwise return null.
	# 3. Build the message, set its protocol_version from `data` (not this
	#    build's), and return it.
	assert(false, "not implemented: step 3.1")
	return null
