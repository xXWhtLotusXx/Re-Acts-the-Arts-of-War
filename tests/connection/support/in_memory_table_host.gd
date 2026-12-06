class_name InMemoryTableHost
extends TableHost

## A TableHost whose phones are made by the test: each phone_joins() returns the
## phone's end of a new in-memory pipe and hands the table's end to the table.

var _codec: MessageCodec
var _waiting: Array[PlayerConnection] = []
var _opened_with: JoinTicket
var _advertised: LobbyListing


func _init(codec: MessageCodec) -> void:
	# Plain-English implementation:
	# 1. Keep the codec.
	assert(false, "not implemented: step 3.2")


func open(ticket: JoinTicket) -> Error:
	# Plain-English implementation:
	# 1. Keep the ticket and return OK.
	assert(false, "not implemented: step 3.2")
	return FAILED


func advertise(listing: LobbyListing) -> void:
	# Plain-English implementation:
	# 1. Keep the listing, for tests to read (see advertised).
	assert(false, "not implemented: step 3.2")


## What the table last advertised, for tests.
func advertised() -> LobbyListing:
	# Plain-English implementation:
	# 1. Return the kept listing (null before any).
	assert(false, "not implemented: step 3.2")
	return null


func poll(_elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Nothing to do: phones arrive through phone_joins.
	assert(false, "not implemented: step 3.2")


func take_new_connections() -> Array[PlayerConnection]:
	# Plain-English implementation:
	# 1. Return the table ends waiting and forget them.
	assert(false, "not implemented: step 3.2")
	return []


func close() -> void:
	# Plain-English implementation:
	# 1. Drop the table ends still waiting.
	assert(false, "not implemented: step 3.2")


## A new phone: links a fresh pair, queues the table's end, returns the phone's.
func phone_joins() -> InMemoryConnection:
	# Plain-English implementation:
	# 1. Make two ends with the codec and link them.
	# 2. Queue the table's end for take_new_connections and return the phone's.
	assert(false, "not implemented: step 3.2")
	return null
