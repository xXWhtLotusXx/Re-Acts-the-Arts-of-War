class_name LocalNetworkTableHost
extends TableHost

## The table on the local Wi-Fi: a WebSocket server, plus an answer service for
## phones asking "which tables are here?" (their lobby list) or "who holds this
## session token?" (after scanning a QR code or picking a lobby).
##
## Phones ask; the table answers, and the phone connects to the address the
## answer came from. (The plan had the table announcing itself, but Android
## phones often can't receive broadcasts without a multicast lock, and a PC with
## several network adapters, such as VirtualBox, Hyper-V, WSL or Docker, can't
## reliably tell which of its addresses the phones can reach. Replying to the
## question sidesteps both.)
##
## One of the only classes allowed to know about addresses and ports (vetting
## rule V23).

## The UDP port phones ask on. Fixed, so a phone knows where to ask.
const DISCOVERY_PORT: int = 47821
## Bind to every IPv4 network adapter (a phone may reach any of them). IPv4
## explicitly: phones broadcast their questions over IPv4, and a dual-stack
## socket's handling of IPv4 broadcasts differs between platforms.
const EVERY_ADAPTER: String = "0.0.0.0"
## Questions answered per asking address each second, so one device can't
## flood the table.
const QUESTIONS_PER_SECOND_PER_ASKER: int = 4
## Replies a second in all, askers remembered a second, and packets read a poll:
## a flood (from forged addresses too) can't stall the table's frame or grow
## its memory; the operating system drops what isn't read.
const REPLIES_PER_SECOND: int = 32
const MOST_ASKERS_PER_SECOND: int = 256
const MOST_PACKETS_PER_POLL: int = 64
## Handshakes in progress at once, from one device and from all, and how long
## each may take: one device can't use up every slot.
const MOST_HANDSHAKES: int = 8
const MOST_HANDSHAKES_PER_DEVICE: int = 2
const HANDSHAKE_MILLISECONDS: int = 5000

var _factory: LocalNetworkConnectionFactory
var _discovery_messages: LocalNetworkDiscoveryMessages
var _discovery_port: int
var _bind_address: String
var _ticket: JoinTicket
var _listing: LobbyListing
var _server: TCPServer
var _discovery: PacketPeerUDP
var _handshakes_in_progress: Array[WebSocketPeer] = []
var _handshake_ages: Array[int] = []
var _handshake_devices: Array[String] = []
var _questions_this_second: Dictionary[String, int] = {}
var _milliseconds_into_this_second: int = 0
var _replies_this_second: int = 0
var _new_connections: Array[PlayerConnection] = []


## A table uses the defaults; tests pass discovery port 0 (any free port) and
## bind to 127.0.0.1, so they never collide with a running table or trigger the
## firewall prompt.
func _init(factory: LocalNetworkConnectionFactory, discovery_messages: LocalNetworkDiscoveryMessages, discovery_port: int = DISCOVERY_PORT, bind_address: String = EVERY_ADAPTER) -> void:
	# Plain-English implementation:
	# 1. Keep the factory, the discovery messages, the discovery port and the
	#    bind address.
	_factory = factory
	_discovery_messages = discovery_messages
	_discovery_port = discovery_port
	_bind_address = bind_address


func open(ticket: JoinTicket) -> Error:
	# Plain-English implementation:
	# 1. Keep the ticket, and advertise it as waiting for a creator until told
	#    otherwise.
	# 2. Start the TCP server on any free port at the bind address.
	# 3. Bind the discovery UDP socket on the discovery port at the bind address.
	# 4. Return OK, or the first error (closing whatever had started), so the
	#    lobby can say the table couldn't open (a second table on this PC, say).
	_ticket = ticket
	_listing = LobbyListing.new(ticket.session_token, "", LobbyListing.Visibility.WAITING_FOR_CREATOR, 2)
	_server = TCPServer.new()
	var listening: Error = _server.listen(0, _bind_address)
	if listening != OK:
		# A host that couldn't open must look unopened to poll().
		_server = null
		return listening
	_discovery = PacketPeerUDP.new()
	var bound: Error = _discovery.bind(_discovery_port, _bind_address)
	if bound != OK:
		_server.stop()
		_server = null
		_discovery = null
		return bound
	return OK


func change_ticket(ticket: JoinTicket) -> void:
	# Plain-English implementation:
	# 1. Keep the new ticket, so discovery replies answer only its session
	#    token, and advertise it as waiting for a creator until told otherwise.
	_ticket = ticket
	_listing = LobbyListing.new(ticket.session_token, "", LobbyListing.Visibility.WAITING_FOR_CREATOR, 2)


func advertise(listing: LobbyListing) -> void:
	# Plain-English implementation:
	# 1. Keep the listing for the answers to come.
	_listing = listing


func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Each new second, forget the question counts.
	# 2. Answer discovery questions (see _answer_questions): a question for any
	#    table only once a lobby exists (while waiting for a creator, only a
	#    phone that scanned the TV's QR code may create it), a question for a
	#    session token only when the token is ours. Never the password.
	# 3. Take waiting TCP connections and start a server-side WebSocket handshake
	#    on each, while fewer than MOST_HANDSHAKES are in progress and fewer than
	#    MOST_HANDSHAKES_PER_DEVICE from that device; others are refused.
	# 4. Poll the handshakes; each one that opens becomes the factory's
	#    connection over it, among the new connections; each one that fails or
	#    takes over HANDSHAKE_MILLISECONDS is dropped.
	if _server == null:
		return
	_milliseconds_into_this_second += elapsed_milliseconds
	if _milliseconds_into_this_second >= 1000:
		_milliseconds_into_this_second = 0
		_questions_this_second.clear()
		_replies_this_second = 0
	_answer_questions()
	while _server.is_connection_available():
		var stream: StreamPeerTCP = _server.take_connection()
		var from_this_device: int = _handshake_devices.count(stream.get_connected_host())
		if _handshakes_in_progress.size() >= MOST_HANDSHAKES or from_this_device >= MOST_HANDSHAKES_PER_DEVICE:
			stream.disconnect_from_host()
			continue
		var socket: WebSocketPeer = WebSocketPeer.new()
		if socket.accept_stream(stream) == OK:
			_handshakes_in_progress.append(socket)
			_handshake_ages.append(0)
			_handshake_devices.append(stream.get_connected_host())
	var still_shaking: Array[WebSocketPeer] = []
	var still_shaking_ages: Array[int] = []
	var still_shaking_devices: Array[String] = []
	for index: int in range(_handshakes_in_progress.size()):
		var socket: WebSocketPeer = _handshakes_in_progress[index]
		var age: int = _handshake_ages[index] + elapsed_milliseconds
		socket.poll()
		var state: WebSocketPeer.State = socket.get_ready_state()
		if state == WebSocketPeer.STATE_OPEN:
			_new_connections.append(_factory.connection_over(socket))
		elif state == WebSocketPeer.STATE_CONNECTING and age <= HANDSHAKE_MILLISECONDS:
			still_shaking.append(socket)
			still_shaking_ages.append(age)
			still_shaking_devices.append(_handshake_devices[index])
		else:
			socket.close()
	_handshakes_in_progress = still_shaking
	_handshake_ages = still_shaking_ages
	_handshake_devices = still_shaking_devices


func take_new_connections() -> Array[PlayerConnection]:
	# Plain-English implementation:
	# 1. Return the new connections and forget them.
	var taken: Array[PlayerConnection] = _new_connections
	_new_connections = []
	return taken


func close() -> void:
	# Plain-English implementation:
	# 1. Stop the server and the discovery socket, drop handshakes in progress,
	#    and close the connections nobody has taken.
	if _server != null:
		_server.stop()
	if _discovery != null:
		_discovery.close()
	for socket: WebSocketPeer in _handshakes_in_progress:
		socket.close()
	_handshakes_in_progress.clear()
	_handshake_ages.clear()
	_handshake_devices.clear()
	for connection: PlayerConnection in _new_connections:
		connection.close()
	_new_connections.clear()


## The discovery port actually bound (tests open on port 0 and then tell their
## finder where to ask).
func bound_discovery_port() -> int:
	# Plain-English implementation:
	# 1. Return the discovery socket's local port.
	return _discovery.get_local_port()


func _answer_questions() -> void:
	# Plain-English implementation:
	# 1. Read at most MOST_PACKETS_PER_POLL packets. Skip anything that isn't a
	#    question; or comes from an asker that has used up its questions this
	#    second, or from a new asker once MOST_ASKERS_PER_SECOND are remembered;
	#    or comes once REPLIES_PER_SECOND replies have gone out; or asks for
	#    another session's token; or asks for any table while waiting for a
	#    creator.
	# 2. Reply to the asker's address and port with the listing and the
	#    listening port (no address: the phone uses the reply's source).
	var packets_read: int = 0
	while _discovery.get_available_packet_count() > 0 and packets_read < MOST_PACKETS_PER_POLL:
		packets_read += 1
		var bytes: PackedByteArray = _discovery.get_packet()
		var asker_address: String = _discovery.get_packet_ip()
		var asker_port: int = _discovery.get_packet_port()
		var question: LocalNetworkDiscoveryQuestion = _discovery_messages.read_question(bytes)
		if question == null:
			continue
		var asked: int = _questions_this_second.get(asker_address, 0)
		var is_new_asker: bool = not _questions_this_second.has(asker_address)
		if asked >= QUESTIONS_PER_SECOND_PER_ASKER or _replies_this_second >= REPLIES_PER_SECOND:
			continue
		if is_new_asker and _questions_this_second.size() >= MOST_ASKERS_PER_SECOND:
			continue
		_questions_this_second[asker_address] = asked + 1
		var wanted_token: String = question.session_token
		if not wanted_token.is_empty() and wanted_token != _ticket.session_token:
			continue
		if wanted_token.is_empty() and _listing.visibility == LobbyListing.Visibility.WAITING_FOR_CREATOR:
			continue
		_replies_this_second += 1
		_discovery.set_dest_address(asker_address, asker_port)
		_discovery.put_packet(_discovery_messages.reply(_listing, _server.get_local_port()))
