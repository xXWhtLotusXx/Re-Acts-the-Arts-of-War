class_name QrCodeJoin
extends JoinMethod

## Joining by the table's QR code, or by picking a lobby from the list. The QR
## text is `react-arts-of-war:join?token=<session token>`: no address in it, so
## the same QR works for local and internet play. Finding and reaching tables
## is the TableFinder's job.

const QR_PREFIX: String = "react-arts-of-war:join?"

var _finder: TableFinder


func _init(finder: TableFinder) -> void:
	# Plain-English implementation:
	# 1. Keep the table finder.
	_finder = finder


func qr_text_for(ticket: JoinTicket) -> String:
	# Plain-English implementation:
	# 1. Return QR_PREFIX + "token=<session token>" (tokens are lowercase
	#    hexadecimal, see SessionSecrets, so nothing needs escaping).
	return QR_PREFIX + "token=" + ticket.session_token


func ticket_from_qr_text(text: String) -> JoinTicket:
	# Plain-English implementation:
	# 1. Return null unless the text starts with QR_PREFIX.
	# 2. Split the rest on "&" into key=value pairs; require exactly one
	#    "token", non-empty lowercase hexadecimal; otherwise return null.
	# 3. Return the ticket.
	if not text.begins_with(QR_PREFIX):
		return null
	var pairs: PackedStringArray = text.substr(QR_PREFIX.length()).split("&")
	if pairs.size() != 1 or not pairs[0].begins_with("token="):
		return null
	var token: String = pairs[0].substr("token=".length())
	if token.is_empty() or not _is_lowercase_hexadecimal(token):
		return null
	return JoinTicket.new(token)


func ticket_for(listing: LobbyListing) -> JoinTicket:
	# Plain-English implementation:
	# 1. Return a ticket with the listing's session token.
	return JoinTicket.new(listing.session_token)


func search_for_lobbies() -> void:
	# Plain-English implementation:
	# 1. Ask the table finder to start looking.
	_finder.search_for_lobbies()


func stop_searching() -> void:
	# Plain-English implementation:
	# 1. Ask the table finder to stop looking.
	_finder.stop_searching()


func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll the table finder.
	_finder.poll(elapsed_milliseconds)


func lobbies_found() -> Array[LobbyListing]:
	# Plain-English implementation:
	# 1. Return the table finder's lobbies.
	return _finder.lobbies_found()


func connect_to(ticket: JoinTicket) -> PlayerConnection:
	# Plain-English implementation:
	# 1. Return the table finder's connection for the ticket.
	return _finder.connect_to(ticket)


func _is_lowercase_hexadecimal(text: String) -> bool:
	# Plain-English implementation:
	# 1. Return true when every character is a digit or a lowercase a to f.
	for character: String in text:
		if not "0123456789abcdef".contains(character):
			return false
	return true
