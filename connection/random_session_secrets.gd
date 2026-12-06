class_name RandomSessionSecrets
extends SessionSecrets

## Tickets, tokens and seeds from the operating system's secure random bytes
## (Crypto), never from the game's seeded generator: they must not be
## predictable, and they are not part of any match.

## 16 random bytes: 128 bits, far beyond guessing.
const TOKEN_BYTES: int = 16

var _crypto: Crypto = Crypto.new()


func new_ticket() -> JoinTicket:
	# Plain-English implementation:
	# 1. Return a ticket with a new token (see new_seat_token).
	return JoinTicket.new(new_seat_token())


func new_seat_token() -> String:
	# Plain-English implementation:
	# 1. Return TOKEN_BYTES random bytes as lowercase hexadecimal text.
	return _crypto.generate_random_bytes(TOKEN_BYTES).hex_encode()


func new_match_seed() -> int:
	# Plain-English implementation:
	# 1. Return 8 random bytes as a signed 64-bit integer.
	return _crypto.generate_random_bytes(8).decode_s64(0)
