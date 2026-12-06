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


func question_for_any_table() -> PackedByteArray:
	# Plain-English implementation:
	# 1. Return the question prefix alone.
	return QUESTION_PREFIX.to_utf8_buffer()


func question_for_session(session_token: String) -> PackedByteArray:
	# Plain-English implementation:
	# 1. Return the question prefix and "token=<session token>".
	return (QUESTION_PREFIX + "token=" + session_token.uri_encode()).to_utf8_buffer()


func read_question(bytes: PackedByteArray) -> Dictionary:
	# Plain-English implementation:
	# 1. Read the fields after the question prefix (none for "any table").
	# 2. Return {"session_token": ""} for no fields, {"session_token": token} for
	#    exactly a "token" field, and {} for anything else.
	var fields: Dictionary = _fields_after(bytes, QUESTION_PREFIX)
	if fields.get("ok") != true:
		return {}
	var values: Dictionary = fields["values"]
	if values.is_empty():
		return {"session_token": ""}
	if values.size() == 1 and values.has("token") and not values["token"].is_empty():
		return {"session_token": values["token"]}
	return {}


func reply(listing: LobbyListing, port: int) -> PackedByteArray:
	# Plain-English implementation:
	# 1. Return the reply prefix and the port, token, name, visibility and free
	#    seats, each percent-encoded.
	var text: String = REPLY_PREFIX + "port=%d&token=%s&name=%s&visibility=%d&seats_free=%d" % [
		port, listing.session_token.uri_encode(), listing.lobby_name.uri_encode(), listing.visibility, listing.seats_free]
	return text.to_utf8_buffer()


func read_reply(bytes: PackedByteArray) -> Dictionary:
	# Plain-English implementation:
	# 1. Read the fields after the reply prefix; require exactly port, token,
	#    name, visibility and seats_free, with whole numbers where numbers belong,
	#    a non-empty token, a port from 1 to 65535 and a known visibility.
	# 2. Return {"listing": the LobbyListing, "port": port}, or {} for anything
	#    else.
	var fields: Dictionary = _fields_after(bytes, REPLY_PREFIX)
	if fields.get("ok") != true:
		return {}
	var values: Dictionary = fields["values"]
	var keys: Array = values.keys()
	keys.sort()
	if keys != ["name", "port", "seats_free", "token", "visibility"]:
		return {}
	for number_key: String in ["port", "seats_free", "visibility"]:
		if not values[number_key].is_valid_int():
			return {}
	var port: int = values["port"].to_int()
	var visibility: int = values["visibility"].to_int()
	if values["token"].is_empty() or port < 1 or port > 65535 or not LobbyListing.Visibility.values().has(visibility):
		return {}
	var listing: LobbyListing = LobbyListing.new(values["token"], values["name"], visibility, values["seats_free"].to_int())
	return {"listing": listing, "port": port}


## {"ok": true, "values": {key: decoded value}} for a text starting with
## `prefix` whose fields are distinct key=value pairs; {"ok": false} otherwise.
func _fields_after(bytes: PackedByteArray, prefix: String) -> Dictionary:
	# Plain-English implementation:
	# 1. Refuse packets longer than LONGEST_MESSAGE_BYTES, and texts not starting
	#    with the prefix.
	# 2. Split the rest on "&"; each part must be key=value with a key not seen
	#    before; percent-decode each value.
	# 3. Return the values found (none when nothing follows the prefix).
	if bytes.size() > LONGEST_MESSAGE_BYTES:
		return {"ok": false}
	var text: String = bytes.get_string_from_utf8()
	if not text.begins_with(prefix):
		return {"ok": false}
	var rest: String = text.substr(prefix.length())
	var values: Dictionary = {}
	if rest.is_empty():
		return {"ok": true, "values": values}
	for part: String in rest.split("&"):
		var equals_at: int = part.find("=")
		if equals_at <= 0:
			return {"ok": false}
		var key: String = part.substr(0, equals_at)
		if values.has(key):
			return {"ok": false}
		values[key] = part.substr(equals_at + 1).uri_decode()
	return {"ok": true, "values": values}
