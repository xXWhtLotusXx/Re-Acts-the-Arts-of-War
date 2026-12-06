class_name QrCodeJoin
extends JoinMethod

## Joining by the table's QR code or its typed 4-digit code. The QR text is
## `react-arts-of-war:join?code=4821&token=<session token>`: no address in it,
## so the same QR works for local and internet play. Finding and reaching the
## table is the TableFinder's job.

const QR_PREFIX: String = "react-arts-of-war:join?"

var _finder: TableFinder


func _init(finder: TableFinder) -> void:
	# Plain-English implementation:
	# 1. Keep the table finder.
	assert(false, "not implemented: step 3.2")


func qr_text_for(ticket: JoinTicket) -> String:
	# Plain-English implementation:
	# 1. Return QR_PREFIX + "code=<code>&token=<session token>" (the token is
	#    URL-safe already, see SessionSecrets).
	assert(false, "not implemented: step 3.2")
	return ""


func ticket_from_qr_text(text: String) -> JoinTicket:
	# Plain-English implementation:
	# 1. Return null unless the text starts with QR_PREFIX.
	# 2. Split the rest on "&" into key=value pairs; require exactly "code" and
	#    "token", each once, the code exactly 4 digits and the token non-empty
	#    and URL-safe; otherwise return null.
	# 3. Return the ticket.
	assert(false, "not implemented: step 3.2")
	return null


func ticket_from_typed_code(typed: String) -> JoinTicket:
	# Plain-English implementation:
	# 1. Strip spaces; return null unless exactly 4 digits remain.
	# 2. Return a ticket with that code and no session token.
	assert(false, "not implemented: step 3.2")
	return null


func connect_to(ticket: JoinTicket) -> PlayerConnection:
	# Plain-English implementation:
	# 1. Return the table finder's connection for the ticket.
	assert(false, "not implemented: step 3.2")
	return null
