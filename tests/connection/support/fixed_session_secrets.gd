class_name FixedSessionSecrets
extends SessionSecrets

## Known secrets for tests: code "4821", session token "session-token", seat
## tokens "seat-token-1", "seat-token-2", ... and a chosen match seed.

var _match_seed: int
var _seat_tokens_made: int = 0


func _init(match_seed: int) -> void:
	# Plain-English implementation:
	# 1. Keep the match seed.
	assert(false, "not implemented: step 3.2")


func new_ticket() -> JoinTicket:
	# Plain-English implementation:
	# 1. Return the ticket ("4821", "session-token").
	assert(false, "not implemented: step 3.2")
	return null


func new_seat_token() -> String:
	# Plain-English implementation:
	# 1. Count one more seat token and return "seat-token-<count>".
	assert(false, "not implemented: step 3.2")
	return ""


func new_match_seed() -> int:
	# Plain-English implementation:
	# 1. Return the kept match seed.
	assert(false, "not implemented: step 3.2")
	return 0
