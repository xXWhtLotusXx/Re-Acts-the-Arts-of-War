class_name FixedSessionSecrets
extends SessionSecrets

## Known secrets for tests: the session token "5e55" followed by the given
## suffix, seat tokens "5ea7" followed by a count, and a chosen match seed. All
## lowercase hexadecimal, like real tokens.

var _session_suffix: String
var _match_seed: int
var _seat_tokens_made: int = 0


## `session_suffix` lets a test run two tables with different tokens.
func _init(session_suffix: String, match_seed: int) -> void:
	# Plain-English implementation:
	# 1. Keep the session token's suffix and the match seed.
	assert(false, "not implemented: step 3.2")


func new_ticket() -> JoinTicket:
	# Plain-English implementation:
	# 1. Return a ticket with the token "5e55" + the suffix.
	assert(false, "not implemented: step 3.2")
	return null


func new_seat_token() -> String:
	# Plain-English implementation:
	# 1. Count one more seat token and return "5ea7" + the count.
	assert(false, "not implemented: step 3.2")
	return ""


func new_match_seed() -> int:
	# Plain-English implementation:
	# 1. Return the kept match seed.
	assert(false, "not implemented: step 3.2")
	return 0
