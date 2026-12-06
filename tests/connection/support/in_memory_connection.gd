class_name InMemoryConnection
extends PlayerConnection

## One end of a pipe that lives in memory, for testing the table without
## sockets. Messages still go through a MessageCodec as bytes, so what a phone
## receives is exactly what it would receive over the network.

var _codec: MessageCodec
## The far end, held weakly: the two ends would otherwise keep each other alive
## for ever.
var _other_end_reference: WeakRef
var _inbox: Array[PackedByteArray] = []
var _received: Array[ProtocolMessage] = []
var _closed: bool = false
var _all_received_bytes: Array[PackedByteArray] = []
## Which "device" this end stands for; tests set it to play one device on
## several connections.
var _device_key: String = "in-memory device"


func _init(codec: MessageCodec) -> void:
	# Plain-English implementation:
	# 1. Keep the codec.
	_codec = codec


## Joins two fresh ends into one open pipe.
func link_to(other_end: InMemoryConnection) -> void:
	# Plain-English implementation:
	# 1. Point each end at the other.
	_other_end_reference = weakref(other_end)
	other_end._other_end_reference = weakref(self)


func send(message: ProtocolMessage) -> void:
	# Plain-English implementation:
	# 1. Unless closed, encode the message and put the bytes in the other end's
	#    inbox.
	if is_closed():
		return
	_other_end().receive_raw(_codec.encode(message))


func poll(_elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Decode every byte string in the inbox, in order, keeping the messages;
	#    bytes that don't decode close this end, as a real connection would.
	# 2. Empty the inbox.
	for bytes: PackedByteArray in _inbox:
		var message: ProtocolMessage = _codec.decode(bytes)
		if message == null:
			close()
			break
		_received.append(message)
	_inbox.clear()


func take_messages() -> Array[ProtocolMessage]:
	# Plain-English implementation:
	# 1. Return the received messages in order and forget them.
	var taken: Array[ProtocolMessage] = _received
	_received = []
	return taken


func is_open() -> bool:
	# Plain-English implementation:
	# 1. Return true when linked and neither end is closed.
	return _other_end() != null and not is_closed()


func is_closed() -> bool:
	# Plain-English implementation:
	# 1. Return true when this end or the other end was closed, or the other end
	#    is gone.
	var other: InMemoryConnection = _other_end()
	return _closed or (_other_end_reference != null and (other == null or other._closed))


func close() -> void:
	# Plain-English implementation:
	# 1. Mark this end closed (the other end then sees it closed too).
	_closed = true
	_inbox.clear()


## Every byte string this end has been sent, in order, for the non-interference
## test (V22). Also lets a test send raw bytes: see receive_raw.
func received_bytes() -> Array[PackedByteArray]:
	# Plain-English implementation:
	# 1. Return a copy of every byte string that reached this end, in order.
	return _all_received_bytes.duplicate()


## Puts raw bytes in this end's inbox, as if the other end had sent them (for
## hostile-input tests).
func receive_raw(bytes: PackedByteArray) -> void:
	# Plain-English implementation:
	# 1. Add the bytes to the inbox, unless this end is closed.
	if is_closed():
		return
	_inbox.append(bytes)
	_all_received_bytes.append(bytes)


## Sends raw bytes to the other end, as a hostile phone might.
func send_raw(bytes: PackedByteArray) -> void:
	# Plain-English implementation:
	# 1. Unless closed, put the bytes in the other end's inbox as they are.
	if is_closed():
		return
	_other_end().receive_raw(bytes)


func _other_end() -> InMemoryConnection:
	# Plain-English implementation:
	# 1. Return the far end, or null before linking or once it is gone.
	if _other_end_reference == null:
		return null
	return _other_end_reference.get_ref() as InMemoryConnection


func sender_key() -> String:
	# Plain-English implementation:
	# 1. Return the other end's device key: the device this connection comes
	#    from ("" before linking).
	var other: InMemoryConnection = _other_end()
	return other._device_key if other != null else ""


## Makes this end stand for `device_key`, as seen from the other end.
func be_device(device_key: String) -> void:
	# Plain-English implementation:
	# 1. Keep the device key.
	_device_key = device_key
