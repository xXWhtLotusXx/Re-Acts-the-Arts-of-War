class_name FixedSessionSecrets
extends SessionSecrets

## Known secrets for tests: the session token "5e55" followed by the given
## suffix (and, from the second ticket on, the ticket's number, so a new lobby
## gets a new token), seat tokens "5ea7" followed by a count, and a chosen
## match seed. All lowercase hexadecimal, like real tokens.

var _session_suffix: String
var _match_seed: int
var _seat_tokens_made: int = 0
var _tickets_made: int = 0


## `session_suffix` lets a test run two tables with different tokens.
func _init(session_suffix: String, match_seed: int) -> void:
	# Plain-English implementation:
	# 1. Keep the session token's suffix and the match seed.
	_session_suffix = session_suffix
	_match_seed = match_seed


func new_ticket() -> JoinTicket:
	# Plain-English implementation:
	# 1. Count one more ticket. Return a ticket with the token "5e55" + the
	#    suffix, followed by the count for every ticket after the first.
	_tickets_made += 1
	if _tickets_made == 1:
		return JoinTicket.new("5e55" + _session_suffix)
	return JoinTicket.new("5e55%s%d" % [_session_suffix, _tickets_made])


func new_seat_token() -> String:
	# Plain-English implementation:
	# 1. Count one more seat token and return "5ea7" + the count.
	_seat_tokens_made += 1
	return "5ea7%d" % _seat_tokens_made


func new_match_seed() -> int:
	# Plain-English implementation:
	# 1. Return the kept match seed.
	return _match_seed
