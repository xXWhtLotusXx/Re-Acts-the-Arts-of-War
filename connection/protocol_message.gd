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
}

## Why a CREATE_LOBBY was refused. Numbers fixed forever, as for Kind.
enum LobbySettingsProblem {
	## Empty, or longer than LobbyListing.LONGEST_LOBBY_NAME characters.
	BAD_NAME = 0,
	## A private lobby's password outside the allowed length, or a public
	## lobby given one.
	BAD_PASSWORD = 1,
	## Visibility other than PUBLIC or PRIVATE.
	BAD_VISIBILITY = 2,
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
## checked (a String "session_token"), so the table can answer it with
## VERSION_MISMATCH.
static func from_dict(data: Dictionary) -> ProtocolMessage:
	# Plain-English implementation:
	# 1. Check "kind" is an int naming a Kind, "protocol_version" an int, and
	#    "payload" a Dictionary; otherwise return null.
	# 2. For this protocol version, check the payload has exactly the keys listed
	#    for its kind, each of the listed type (arrays element by element,
	#    StringName accepted only as StringName); for another version, check only
	#    that JOIN and REJOIN hold a String "session_token". Otherwise return
	#    null.
	# 3. Build the message, set its protocol_version from `data` (not this
	#    build's), and return it.
	assert(false, "not implemented: step 3.1")
	return null
