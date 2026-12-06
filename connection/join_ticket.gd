class_name JoinTicket
extends RefCounted

## What identifies one table's game session to a phone: the 4-digit code shown
## on the table (and typed, when a phone can't scan), plus the session token the
## QR code also carries. Plain data. Local and internet play use the same ticket
## (vetting rule V23).

## Exactly 4 digits, as text so leading zeros survive ("0421").
var code: String
## The QR code's session token; empty when the code was typed. It tells two
## tables that happen to share a code apart.
var session_token: String


func _init(join_code: String, join_session_token: String) -> void:
	# Plain-English implementation:
	# 1. Keep the code and the session token.
	assert(false, "not implemented: step 3.2")
