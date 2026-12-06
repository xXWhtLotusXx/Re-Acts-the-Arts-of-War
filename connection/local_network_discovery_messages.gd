@abstract
class_name LocalNetworkDiscoveryMessages
extends RefCounted

## The short messages phones and tables exchange on the Wi-Fi to find each
## other: a phone's question ("which tables are here?", or "who holds this
## session token?") and a table's reply (its listing and the port to connect
## to). Never a password.

## The question every table answers.
@abstract func question_for_any_table() -> PackedByteArray

## The question only the table holding `session_token` answers.
@abstract func question_for_session(session_token: String) -> PackedByteArray

## The question, or null for anything else.
@abstract func read_question(bytes: PackedByteArray) -> LocalNetworkDiscoveryQuestion

## A table's reply: what its listing says, and the port phones connect to.
@abstract func reply(listing: LobbyListing, port: int) -> PackedByteArray

## The reply, or null for anything else.
@abstract func read_reply(bytes: PackedByteArray) -> LocalNetworkDiscoveryReply
