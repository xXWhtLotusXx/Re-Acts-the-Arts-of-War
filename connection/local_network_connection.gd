class_name LocalNetworkConnection
extends PlayerConnection

## A PlayerConnection over a WebSocket on the local Wi-Fi. One of the only
## classes allowed to know about addresses, ports and sockets (vetting rule
## V23); everything else sees just messages. Each WebSocket message carries one
## encoded ProtocolMessage.

## Undelivered messages a phone may pile up before it counts as flooding and is
## closed.
const MOST_WAITING_MESSAGES: int = 64

var _socket: WebSocketPeer
var _codec: MessageCodec
var _outgoing: Array[ProtocolMessage] = []
var _received: Array[ProtocolMessage] = []


## Wraps a socket that is connecting or connected: on the table, one the host
## accepted; on the phone, one the finder started.
func _init(socket: WebSocketPeer, codec: MessageCodec) -> void:
	# Plain-English implementation:
	# 1. Keep the socket and the codec.
	assert(false, "not implemented: step 3.2")


func send(message: ProtocolMessage) -> void:
	# Plain-English implementation:
	# 1. If the socket is open, send the encoded message as one binary WebSocket
	#    message; otherwise queue it for when it opens (dropped if it closes).
	assert(false, "not implemented: step 3.2")


func poll(_elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll the socket.
	# 2. Once it is open, send any queued messages in order.
	# 3. Decode every waiting packet and keep the messages; close the socket on
	#    bytes that don't decode, or once more than MOST_WAITING_MESSAGES are
	#    kept undelivered (flooding).
	assert(false, "not implemented: step 3.2")


func take_messages() -> Array[ProtocolMessage]:
	# Plain-English implementation:
	# 1. Return the received messages in order and forget them.
	assert(false, "not implemented: step 3.2")
	return []


func is_open() -> bool:
	# Plain-English implementation:
	# 1. Return whether the socket's state is open.
	assert(false, "not implemented: step 3.2")
	return false


func is_closed() -> bool:
	# Plain-English implementation:
	# 1. Return whether the socket's state is closed.
	assert(false, "not implemented: step 3.2")
	return false


func close() -> void:
	# Plain-English implementation:
	# 1. Close the socket (normal closure) and drop queued messages.
	assert(false, "not implemented: step 3.2")
