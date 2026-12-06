class_name LocalNetworkConnection
extends PlayerConnection

## A PlayerConnection over a WebSocket on the local Wi-Fi. One of the only
## classes allowed to know about addresses, ports and sockets (vetting rule
## V23); everything else sees just messages. Each WebSocket message carries one
## encoded ProtocolMessage.

## Undelivered messages a phone may pile up before it counts as flooding and is
## closed.
const MOST_WAITING_MESSAGES: int = 64
## A connection still not open after this long (a table gone, a firewall
## dropping the connection) is closed; Godot's WebSocketPeer has no such limit
## of its own (checked in Godot 4.7.2).
const OPEN_WITHIN_MILLISECONDS: int = 5000

var _socket: WebSocketPeer
var _codec: MessageCodec
var _outgoing: Array[ProtocolMessage] = []
var _received: Array[ProtocolMessage] = []
var _connecting_milliseconds: int = 0


## Wraps a socket that is connecting or connected: on the table, one the host
## accepted; on the phone, one the finder started.
func _init(socket: WebSocketPeer, codec: MessageCodec) -> void:
	# Plain-English implementation:
	# 1. Keep the socket and the codec.
	_socket = socket
	_codec = codec


func send(message: ProtocolMessage) -> void:
	# Plain-English implementation:
	# 1. If the socket is open, send the encoded message as one binary WebSocket
	#    message; while it is still connecting, queue it for when it opens;
	#    otherwise (closing or closed) drop it.
	if _socket.get_ready_state() != WebSocketPeer.STATE_OPEN and _socket.get_ready_state() != WebSocketPeer.STATE_CONNECTING:
		return
	if is_open():
		_socket.put_packet(_codec.encode(message))
	else:
		_outgoing.append(message)


func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll the socket. Still connecting after OPEN_WITHIN_MILLISECONDS: close
	#    it.
	# 2. Once it is open, send any queued messages in order.
	# 3. Decode every waiting packet, even after the socket closed (a refusal
	#    usually arrives together with the close), and keep the messages; close
	#    the socket on bytes that don't decode, or once more than
	#    MOST_WAITING_MESSAGES are kept undelivered (flooding).
	_socket.poll()
	if _socket.get_ready_state() == WebSocketPeer.STATE_CONNECTING:
		_connecting_milliseconds += elapsed_milliseconds
		if _connecting_milliseconds > OPEN_WITHIN_MILLISECONDS:
			close()
		return
	if is_open():
		for waiting: ProtocolMessage in _outgoing:
			_socket.put_packet(_codec.encode(waiting))
		_outgoing.clear()
	while _socket.get_available_packet_count() > 0:
		var message: ProtocolMessage = _codec.decode(_socket.get_packet())
		if message == null or _received.size() >= MOST_WAITING_MESSAGES:
			close()
			return
		_received.append(message)


func take_messages() -> Array[ProtocolMessage]:
	# Plain-English implementation:
	# 1. Return the received messages in order and forget them.
	var taken: Array[ProtocolMessage] = _received
	_received = []
	return taken


func is_open() -> bool:
	# Plain-English implementation:
	# 1. Return whether the socket's state is open.
	return _socket.get_ready_state() == WebSocketPeer.STATE_OPEN


func is_closed() -> bool:
	# Plain-English implementation:
	# 1. Return whether the socket's state is closed.
	return _socket.get_ready_state() == WebSocketPeer.STATE_CLOSED


func close() -> void:
	# Plain-English implementation:
	# 1. Close the socket (normal closure) and drop queued messages.
	_socket.close(1000)
	_outgoing.clear()


func sender_key() -> String:
	# Plain-English implementation:
	# 1. Return the address of the device at the other end ("" when unknown).
	return _socket.get_connected_host()
