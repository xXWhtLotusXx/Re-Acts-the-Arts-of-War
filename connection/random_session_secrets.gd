class_name RandomSessionSecrets
extends SessionSecrets

## Tickets, tokens and seeds from the operating system's secure random bytes
## (Crypto), never from the game's seeded generator: they must not be
## predictable, and they are not part of any match.

## 16 random bytes: 128 bits, far beyond guessing.
const TOKEN_BYTES: int = 16


func new_ticket() -> JoinTicket:
	# Plain-English implementation:
	# 1. Take 4 random bytes as a number and keep it modulo 10000, zero-padded to
	#    4 digits.
	# 2. Return a ticket with that code and a new token (see new_seat_token).
	assert(false, "not implemented: step 3.2")
	return null


func new_seat_token() -> String:
	# Plain-English implementation:
	# 1. Return TOKEN_BYTES random bytes as hexadecimal text (URL-safe).
	assert(false, "not implemented: step 3.2")
	return ""


func new_match_seed() -> int:
	# Plain-English implementation:
	# 1. Return 8 random bytes as a signed 64-bit integer.
	assert(false, "not implemented: step 3.2")
	return 0
