class_name LocalNetworkWebSocketConnectionFactory
extends LocalNetworkConnectionFactory

## Makes LocalNetworkConnections and LocalNetworkFoundTableConnections. (A
## factory creating its products is the composition-root rule's allowed
## exception: this factory is itself built in a composition root.)

var _codec: MessageCodec
var _discovery: LocalNetworkDiscoveryMessages


func _init(codec: MessageCodec, discovery: LocalNetworkDiscoveryMessages) -> void:
	# Plain-English implementation:
	# 1. Keep the codec and the discovery messages.
	_codec = codec
	_discovery = discovery


func connection_over(socket: WebSocketPeer) -> PlayerConnection:
	# Plain-English implementation:
	# 1. Return a LocalNetworkConnection over the socket with the codec.
	return LocalNetworkConnection.new(socket, _codec)


func connection_searching_for(ticket: JoinTicket, question_address: String, question_port: int) -> PlayerConnection:
	# Plain-English implementation:
	# 1. Return a LocalNetworkFoundTableConnection for the ticket, asking at that
	#    address and port, that becomes a LocalNetworkConnection (made by this
	#    factory) once the table answers.
	return LocalNetworkFoundTableConnection.new(ticket, question_address, question_port, self, _discovery)
