@abstract
class_name LocalNetworkConnectionFactory
extends RefCounted

## Makes the Wi-Fi connections the table host and the table finder hand out, one
## per phone or per search.

## The connection over a WebSocket the table host accepted.
@abstract func connection_over(socket: WebSocketPeer) -> PlayerConnection

## A connection that first finds the table holding `ticket` (asking at
## `question_address`, on `question_port`) and then connects to it.
@abstract func connection_searching_for(ticket: JoinTicket, question_address: String, question_port: int) -> PlayerConnection
