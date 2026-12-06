class_name JoinTicket
extends RefCounted

## Which table session a phone wants to join: the session token from the
## table's QR code, or from the lobby the player picked in the list. A private
## lobby's password isn't part of the ticket: the player types it, and it goes
## in the JOIN message. Plain data. Local and internet play use the same ticket
## (vetting rule V23).

var session_token: String


func _init(join_session_token: String) -> void:
	# Plain-English implementation:
	# 1. Keep the session token.
	assert(false, "not implemented: step 3.2")
