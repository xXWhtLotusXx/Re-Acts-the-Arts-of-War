class_name LocalNetworkDiscoveryTextMessages
extends LocalNetworkDiscoveryMessages

## Discovery messages as short UTF-8 texts:
## - question: "react-arts-of-war:who?" or "react-arts-of-war:who?token=<token>"
## - reply: "react-arts-of-war:here?port=<port>&token=<token>&name=<name>&
##   visibility=<number>&seats_free=<number>"
## Each value is percent-encoded, so a lobby name can't break the format.

const QUESTION_PREFIX: String = "react-arts-of-war:who?"
const REPLY_PREFIX: String = "react-arts-of-war:here?"
## Longer packets are never ours (a reply with the longest name is far shorter).
const LONGEST_MESSAGE_BYTES: int = 512
## The key _fields_after returns for a text that isn't one of ours (a key no
## field can have, as field keys never start with a space).
const NOT_OURS: String = " not ours"


func question_for_any_table() -> PackedByteArray:
	# Plain-English implementation:
	# 1. Return the question prefix alone.
	return QUESTION_PREFIX.to_utf8_buffer()


func question_for_session(session_token: String) -> PackedByteArray:
	# Plain-English implementation:
	# 1. Return the question prefix and "token=<session token>".
	return (QUESTION_PREFIX + "token=" + session_token.uri_encode()).to_utf8_buffer()


func read_question(bytes: PackedByteArray) -> LocalNetworkDiscoveryQuestion:
	# Plain-English implementation:
	# 1. Read the fields after the question prefix (none for "any table").
	# 2. Return a question for any table for no fields, for the token for exactly
	#    a non-empty "token" field, and null for anything else.
	var values: Dictionary = _fields_after(bytes, QUESTION_PREFIX)
	if values.has(NOT_OURS):
		return null
	if values.is_empty():
		return LocalNetworkDiscoveryQuestion.new("")
	if values.size() == 1 and values.has("token") and not values["token"].is_empty():
		return LocalNetworkDiscoveryQuestion.new(values["token"])
	return null


func reply(listing: LobbyListing, port: int) -> PackedByteArray:
	# Plain-English implementation:
	# 1. Return the reply prefix and the port, token, name, visibility and free
	#    seats, each percent-encoded.
	var text: String = REPLY_PREFIX + "port=%d&token=%s&name=%s&visibility=%d&seats_free=%d" % [
		port, listing.session_token.uri_encode(), listing.lobby_name.uri_encode(), listing.visibility, listing.seats_free]
	return text.to_utf8_buffer()


func read_reply(bytes: PackedByteArray) -> LocalNetworkDiscoveryReply:
	# Plain-English implementation:
	# 1. Read the fields after the reply prefix; require exactly port, token,
	#    name, visibility and seats_free, with whole numbers where numbers belong,
	#    a non-empty token, a port from 1 to 65535, a known visibility, a name of
	#    at most LONGEST_LOBBY_NAME safe characters and 0 to MOST_SEATS_FREE free
	#    seats (the table's own limits).
	# 2. Return the reply, or null for anything else.
	var values: Dictionary = _fields_after(bytes, REPLY_PREFIX)
	if values.has(NOT_OURS):
		return null
	var keys: Array = values.keys()
	keys.sort()
	if keys != ["name", "port", "seats_free", "token", "visibility"]:
		return null
	for number_key: String in ["port", "seats_free", "visibility"]:
		if not values[number_key].is_valid_int():
			return null
	var port: int = values["port"].to_int()
	var visibility: int = values["visibility"].to_int()
	var seats_free: int = values["seats_free"].to_int()
	if values["token"].is_empty() or port < 1 or port > 65535 or not LobbyListing.Visibility.values().has(visibility):
		return null
	if values["name"].length() > LobbyListing.LONGEST_LOBBY_NAME or seats_free < 0 or seats_free > LobbyListing.MOST_SEATS_FREE:
		return null
	var listing: LobbyListing = LobbyListing.new(values["token"], values["name"], visibility, seats_free)
	if not listing.has_a_safe_name():
		return null
	return LocalNetworkDiscoveryReply.new(listing, port)


## The decoded key=value fields of a text starting with `prefix` (empty when
## nothing follows it), or {NOT_OURS: true} when it isn't one of ours.
func _fields_after(bytes: PackedByteArray, prefix: String) -> Dictionary:
	# Plain-English implementation:
	# 1. Refuse packets longer than LONGEST_MESSAGE_BYTES, and texts not starting
	#    with the prefix.
	# 2. Split the rest on "&"; each part must be key=value with a key not seen
	#    before; percent-decode each value.
	# 3. Return the values found (none when nothing follows the prefix).
	if bytes.size() > LONGEST_MESSAGE_BYTES:
		return {NOT_OURS: true}
	var text: String = bytes.get_string_from_utf8()
	if not text.begins_with(prefix):
		return {NOT_OURS: true}
	var rest: String = text.substr(prefix.length())
	var values: Dictionary = {}
	if rest.is_empty():
		return values
	for part: String in rest.split("&"):
		var equals_at: int = part.find("=")
		if equals_at <= 0:
			return {NOT_OURS: true}
		var key: String = part.substr(0, equals_at)
		if values.has(key):
			return {NOT_OURS: true}
		values[key] = part.substr(equals_at + 1).uri_decode()
	return values
