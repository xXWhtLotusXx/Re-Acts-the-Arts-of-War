class_name LocalNetworkFoundTableConnection
extends PlayerConnection

## The phone's connection while it is still looking for its table: it asks the
## Wi-Fi "who holds this code?" and, once a table answers, connects to it by
## WebSocket and from then on passes everything to that connection. Messages
## sent before then wait. One of the only classes allowed to know about
## addresses and ports (vetting rule V23).

## How often to ask, and how long before giving up.
const ASK_EVERY_MILLISECONDS: int = 500
const GIVE_UP_AFTER_MILLISECONDS: int = 5000

var _ticket: JoinTicket
var _question_address: String
var _question_port: int
var _factory: LocalNetworkConnectionFactory
var _asking: PacketPeerUDP
var _found: PlayerConnection
var _waiting: Array[ProtocolMessage] = []
var _elapsed_milliseconds: int = 0
var _given_up: bool = false


func _init(ticket: JoinTicket, question_address: String, question_port: int, factory: LocalNetworkConnectionFactory) -> void:
	# Plain-English implementation:
	# 1. Keep the ticket, where to ask, and the factory that makes the WebSocket
	#    connection once the table is found.
	assert(false, "not implemented: step 3.2")


func send(message: ProtocolMessage) -> void:
	# Plain-English implementation:
	# 1. Once found, pass it to the found connection; before that, keep it
	#    waiting (dropped if the search gives up).
	assert(false, "not implemented: step 3.2")


func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Once found, poll the found connection and stop here.
	# 2. Add the elapsed time; past GIVE_UP_AFTER_MILLISECONDS, give up (close).
	# 3. Every ASK_EVERY_MILLISECONDS, send "react-arts-of-war:who?code=<code>
	#    &token=<session token or empty>" to the question address and port, with
	#    broadcasting enabled (a phone asks 255.255.255.255).
	# 4. Read replies "react-arts-of-war:here?port=<port>&token=<token>". Take
	#    the first whose code was ours and, when the ticket has a session token,
	#    whose token matches it; ignore the rest (anyone on the Wi-Fi could
	#    answer). Connect a WebSocket to the address the reply came from (never
	#    an address written in the reply) on the reply's port, wrap it with the
	#    factory, and send it the waiting messages.
	assert(false, "not implemented: step 3.2")


func take_messages() -> Array[ProtocolMessage]:
	# Plain-English implementation:
	# 1. Return the found connection's messages, or none before it is found.
	assert(false, "not implemented: step 3.2")
	return []


func is_open() -> bool:
	# Plain-English implementation:
	# 1. Return whether the found connection is open (false before it is found).
	assert(false, "not implemented: step 3.2")
	return false


func is_closed() -> bool:
	# Plain-English implementation:
	# 1. Return true after giving up, or when the found connection is closed.
	assert(false, "not implemented: step 3.2")
	return false


func close() -> void:
	# Plain-English implementation:
	# 1. Stop asking, close the found connection if any, and give up.
	assert(false, "not implemented: step 3.2")
