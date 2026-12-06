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
	assert(false, "not implemented: step 3.2")


func qr_text_for(ticket: JoinTicket) -> String:
	# Plain-English implementation:
	# 1. Return QR_PREFIX + "token=<session token>" (tokens are lowercase
	#    hexadecimal, see SessionSecrets, so nothing needs escaping).
	assert(false, "not implemented: step 3.2")
	return ""


func ticket_from_qr_text(text: String) -> JoinTicket:
	# Plain-English implementation:
	# 1. Return null unless the text starts with QR_PREFIX.
	# 2. Split the rest on "&" into key=value pairs; require exactly one
	#    "token", non-empty lowercase hexadecimal; otherwise return null.
	# 3. Return the ticket.
	assert(false, "not implemented: step 3.2")
	return null


func ticket_for(listing: LobbyListing) -> JoinTicket:
	# Plain-English implementation:
	# 1. Return a ticket with the listing's session token.
	assert(false, "not implemented: step 3.2")
	return null


func search_for_lobbies() -> void:
	# Plain-English implementation:
	# 1. Ask the table finder to start looking.
	assert(false, "not implemented: step 3.2")


func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll the table finder.
	assert(false, "not implemented: step 3.2")


func lobbies_found() -> Array[LobbyListing]:
	# Plain-English implementation:
	# 1. Return the table finder's lobbies.
	assert(false, "not implemented: step 3.2")
	return []


func connect_to(ticket: JoinTicket) -> PlayerConnection:
	# Plain-English implementation:
	# 1. Return the table finder's connection for the ticket.
	assert(false, "not implemented: step 3.2")
	return null
