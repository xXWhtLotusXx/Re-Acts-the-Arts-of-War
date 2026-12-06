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
	_codec = codec


func open(ticket: JoinTicket) -> Error:
	# Plain-English implementation:
	# 1. Keep the ticket and return OK.
	_opened_with = ticket
	return OK


func change_ticket(ticket: JoinTicket) -> void:
	# Plain-English implementation:
	# 1. Keep the ticket, as open() does.
	assert(false, "not implemented: step 4.6")


func advertise(listing: LobbyListing) -> void:
	# Plain-English implementation:
	# 1. Keep the listing, for tests to read (see advertised).
	_advertised = listing


## What the table last advertised, for tests.
func advertised() -> LobbyListing:
	# Plain-English implementation:
	# 1. Return the kept listing (null before any).
	return _advertised


func poll(_elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Nothing to do: phones arrive through phone_joins.
	pass


func take_new_connections() -> Array[PlayerConnection]:
	# Plain-English implementation:
	# 1. Return the table ends waiting and forget them.
	var taken: Array[PlayerConnection] = _waiting
	_waiting = []
	return taken


func close() -> void:
	# Plain-English implementation:
	# 1. Drop the table ends still waiting.
	_waiting.clear()


## A new phone: links a fresh pair, queues the table's end, returns the phone's.
func phone_joins() -> InMemoryConnection:
	# Plain-English implementation:
	# 1. Make two ends with the codec and link them.
	# 2. Queue the table's end for take_new_connections and return the phone's.
	var table_end: InMemoryConnection = InMemoryConnection.new(_codec)
	var phone_end: InMemoryConnection = InMemoryConnection.new(_codec)
	table_end.link_to(phone_end)
	_waiting.append(table_end)
	return phone_end
