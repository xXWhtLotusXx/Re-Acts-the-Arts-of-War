class_name LocalNetworkFoundTableConnection
extends PlayerConnection

## The phone's connection while it is still looking for its table: it asks the
## Wi-Fi "who holds this session token?" and, once that table answers, connects
## to it by WebSocket and from then on passes everything to that connection.
## Messages sent before then wait. One of the only classes allowed to know about
## addresses and ports (vetting rule V23).

## How often to ask, and how long before giving up.
const ASK_EVERY_MILLISECONDS: int = 500
const GIVE_UP_AFTER_MILLISECONDS: int = 5000

var _ticket: JoinTicket
var _question_address: String
var _question_port: int
var _factory: LocalNetworkConnectionFactory
var _discovery: LocalNetworkDiscoveryMessages
var _asking: PacketPeerUDP
var _found: PlayerConnection
var _waiting: Array[ProtocolMessage] = []
var _elapsed_milliseconds: int = 0
var _since_asked_milliseconds: int = ASK_EVERY_MILLISECONDS
var _given_up: bool = false


func _init(ticket: JoinTicket, question_address: String, question_port: int, factory: LocalNetworkConnectionFactory, discovery: LocalNetworkDiscoveryMessages) -> void:
	# Plain-English implementation:
	# 1. Keep the ticket, where to ask, the factory that makes the WebSocket
	#    connection once the table is found, and the discovery messages.
	# 2. Open a UDP socket on any free port, with broadcasting enabled, to ask
	#    from; if it can't open, give up at once.
	_ticket = ticket
	_question_address = question_address
	_question_port = question_port
	_factory = factory
	_discovery = discovery
	_asking = PacketPeerUDP.new()
	_asking.set_broadcast_enabled(true)
	if _asking.bind(0, "0.0.0.0") != OK:
		_given_up = true


func send(message: ProtocolMessage) -> void:
	# Plain-English implementation:
	# 1. Once found, pass it to the found connection; before that, keep it
	#    waiting (dropped if the search gives up).
	if _found != null:
		_found.send(message)
	elif not _given_up:
		_waiting.append(message)


func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Once found, poll the found connection (which gives up by itself if it
	#    never opens) and stop here.
	# 2. Add the elapsed time; past GIVE_UP_AFTER_MILLISECONDS, give up (close).
	# 3. Every ASK_EVERY_MILLISECONDS, send the question for the ticket's session
	#    to the question address and port (broadcast: a phone asks
	#    255.255.255.255).
	# 4. Read replies (at most MOST_PACKETS_PER_POLL a poll). Take the first whose listing's token is the ticket's;
	#    ignore the rest (anyone on the Wi-Fi could answer). Connect a WebSocket
	#    to the address the reply came from (never an address written in a
	#    reply) on the reply's port, wrap it with the factory, and send it the
	#    waiting messages.
	if _found != null:
		_found.poll(elapsed_milliseconds)
		return
	if _given_up:
		return
	_elapsed_milliseconds += elapsed_milliseconds
	if _elapsed_milliseconds > GIVE_UP_AFTER_MILLISECONDS:
		close()
		return
	_since_asked_milliseconds += elapsed_milliseconds
	if _since_asked_milliseconds >= ASK_EVERY_MILLISECONDS:
		_since_asked_milliseconds = 0
		_asking.set_dest_address(_question_address, _question_port)
		_asking.put_packet(_discovery.question_for_session(_ticket.session_token))
	var packets_read: int = 0
	while _asking.get_available_packet_count() > 0 and packets_read < LocalNetworkTableFinder.MOST_PACKETS_PER_POLL:
		packets_read += 1
		var bytes: PackedByteArray = _asking.get_packet()
		var table_address: String = _asking.get_packet_ip()
		var answer: LocalNetworkDiscoveryReply = _discovery.read_reply(bytes)
		if answer == null or answer.listing.session_token != _ticket.session_token:
			continue
		var socket: WebSocketPeer = WebSocketPeer.new()
		if socket.connect_to_url("ws://%s:%d" % [table_address, answer.port]) != OK:
			continue
		_found = _factory.connection_over(socket)
		_asking.close()
		for message: ProtocolMessage in _waiting:
			_found.send(message)
		_waiting.clear()
		_found.poll(0)
		return


func take_messages() -> Array[ProtocolMessage]:
	# Plain-English implementation:
	# 1. Return the found connection's messages, or none before it is found.
	if _found == null:
		return []
	return _found.take_messages()


func is_open() -> bool:
	# Plain-English implementation:
	# 1. Return whether the found connection is open (false before it is found).
	return _found != null and _found.is_open()


func is_closed() -> bool:
	# Plain-English implementation:
	# 1. Return true after giving up, or when the found connection is closed.
	return _given_up or (_found != null and _found.is_closed())


func close() -> void:
	# Plain-English implementation:
	# 1. Stop asking, close the found connection if any, and give up.
	_asking.close()
	if _found != null:
		_found.close()
	_waiting.clear()
	_given_up = true


func sender_key() -> String:
	# Plain-English implementation:
	# 1. Return the found connection's key, or "" before the table is found.
	return _found.sender_key() if _found != null else ""
