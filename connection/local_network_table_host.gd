class_name LocalNetworkTableHost
extends TableHost

## The table on the local Wi-Fi: a WebSocket server, plus an answer service
## that tells phones asking "who holds code 4821?" which port to connect to.
##
## Phones ask; the table answers, and the phone connects to the address the
## answer came from. (The plan had the table announcing its code and address,
## but Android phones often can't receive broadcasts without a multicast lock,
## and a PC with several network adapters, such as VirtualBox, Hyper-V, WSL or
## Docker, can't reliably tell which of its addresses the phones can reach.
## Replying to the question sidesteps both.)
##
## One of the only classes allowed to know about addresses and ports (vetting
## rule V23).

## The UDP port phones ask on. Fixed, so a phone knows where to ask.
const DISCOVERY_PORT: int = 47821
## Bind to every network adapter (a phone may reach any of them).
const EVERY_ADAPTER: String = "*"
## Questions answered per asking address each second: a sweep of all 10,000
## codes then takes over 40 minutes instead of a second.
const QUESTIONS_PER_SECOND_PER_ASKER: int = 4
## Handshakes in progress at once, and how long each may take.
const MOST_HANDSHAKES: int = 8
const HANDSHAKE_MILLISECONDS: int = 5000

var _factory: LocalNetworkConnectionFactory
var _discovery_port: int
var _bind_address: String
var _ticket: JoinTicket
var _server: TCPServer
var _discovery: PacketPeerUDP
var _handshakes_in_progress: Array[WebSocketPeer] = []
var _handshake_ages: Array[int] = []
var _questions_this_second: Dictionary[String, int] = {}
var _new_connections: Array[PlayerConnection] = []


## A table uses the defaults; tests pass discovery port 0 (any free port) and
## bind to 127.0.0.1, so they never collide with a running table or trigger the
## firewall prompt.
func _init(factory: LocalNetworkConnectionFactory, discovery_port: int = DISCOVERY_PORT, bind_address: String = EVERY_ADAPTER) -> void:
	# Plain-English implementation:
	# 1. Keep the factory, the discovery port and the bind address.
	assert(false, "not implemented: step 3.2")


func open(ticket: JoinTicket) -> Error:
	# Plain-English implementation:
	# 1. Keep the ticket.
	# 2. Start the TCP server on any free port at the bind address.
	# 3. Bind the discovery UDP socket on the discovery port at the bind address.
	# 4. Return OK, or the first error (closing whatever had started), so the
	#    lobby can say the table couldn't open (a second table on this PC, say).
	assert(false, "not implemented: step 3.2")
	return FAILED


func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Each new second, forget the question counts.
	# 2. Answer discovery questions "react-arts-of-war:who?code=<code>&token=
	#    <token or empty>": only when the code is ours, the token (when given)
	#    is ours, and the asker hasn't used up its questions this second. Reply
	#    to the asker's address and port with "react-arts-of-war:here?port=
	#    <listening port>&token=<session token, or empty if the question had
	#    none>" (no address: the phone uses the reply's source).
	# 3. Take waiting TCP connections, while fewer than MOST_HANDSHAKES are in
	#    progress (others are refused), and start a server-side WebSocket
	#    handshake on each.
	# 4. Poll the handshakes; each one that opens becomes the factory's
	#    connection over it, among the new connections; each one that fails or
	#    takes over HANDSHAKE_MILLISECONDS is dropped.
	assert(false, "not implemented: step 3.2")


func take_new_connections() -> Array[PlayerConnection]:
	# Plain-English implementation:
	# 1. Return the new connections and forget them.
	assert(false, "not implemented: step 3.2")
	return []


func close() -> void:
	# Plain-English implementation:
	# 1. Stop the server and the discovery socket, and drop handshakes in
	#    progress.
	assert(false, "not implemented: step 3.2")


## The discovery port actually bound (tests open on port 0 and then tell their
## finder where to ask).
func bound_discovery_port() -> int:
	# Plain-English implementation:
	# 1. Return the discovery socket's local port.
	assert(false, "not implemented: step 3.2")
	return 0
