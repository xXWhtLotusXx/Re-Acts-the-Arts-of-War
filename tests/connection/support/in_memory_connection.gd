class_name InMemoryConnection
extends PlayerConnection

## One end of a pipe that lives in memory, for testing the table without
## sockets. Messages still go through a MessageCodec as bytes, so what a phone
## receives is exactly what it would receive over the network.

var _codec: MessageCodec
var _other_end: InMemoryConnection
var _inbox: Array[PackedByteArray] = []
var _received: Array[ProtocolMessage] = []
var _closed: bool = false


func _init(codec: MessageCodec) -> void:
	# Plain-English implementation:
	# 1. Keep the codec.
	assert(false, "not implemented: step 3.2")


## Joins two fresh ends into one open pipe.
func link_to(other_end: InMemoryConnection) -> void:
	# Plain-English implementation:
	# 1. Point each end at the other.
	assert(false, "not implemented: step 3.2")


func send(message: ProtocolMessage) -> void:
	# Plain-English implementation:
	# 1. Unless closed, encode the message and put the bytes in the other end's
	#    inbox.
	assert(false, "not implemented: step 3.2")


func poll(_elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Decode every byte string in the inbox, in order, keeping the messages;
	#    bytes that don't decode close this end, as a real connection would.
	# 2. Empty the inbox.
	assert(false, "not implemented: step 3.2")


func take_messages() -> Array[ProtocolMessage]:
	# Plain-English implementation:
	# 1. Return the received messages in order and forget them.
	assert(false, "not implemented: step 3.2")
	return []


func is_open() -> bool:
	# Plain-English implementation:
	# 1. Return true when linked and neither end is closed.
	assert(false, "not implemented: step 3.2")
	return false


func is_closed() -> bool:
	# Plain-English implementation:
	# 1. Return true when this end or the other end was closed.
	assert(false, "not implemented: step 3.2")
	return false


func close() -> void:
	# Plain-English implementation:
	# 1. Mark this end closed (the other end then sees it closed too).
	assert(false, "not implemented: step 3.2")


## Every byte string this end has been sent, in order, for the non-interference
## test (V22). Also lets a test send raw bytes: see receive_raw.
func received_bytes() -> Array[PackedByteArray]:
	# Plain-English implementation:
	# 1. Return a copy of every byte string that reached this end, in order.
	assert(false, "not implemented: step 3.2")
	return []


## Puts raw bytes in this end's inbox, as if the other end had sent them (for
## hostile-input tests).
func receive_raw(bytes: PackedByteArray) -> void:
	# Plain-English implementation:
	# 1. Add the bytes to the inbox, unless this end is closed.
	assert(false, "not implemented: step 3.2")
