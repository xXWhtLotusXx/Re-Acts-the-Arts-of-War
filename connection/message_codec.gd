@abstract
class_name MessageCodec
extends RefCounted

## Turns messages into bytes for a connection and back.

@abstract func encode(message: ProtocolMessage) -> PackedByteArray

## Null for bytes that aren't a message (corrupt, hostile, or from something
## else entirely); never crashes and never creates objects.
@abstract func decode(bytes: PackedByteArray) -> ProtocolMessage
