class_name VariantMessageCodec
extends MessageCodec

## Godot's own binary encoding of the message's dictionary. Decoding never
## allows objects, so a hostile phone can't make the table run code.
##
## Godot's decoder prints an error for bytes it can't read (checked in Godot
## 4.7.2: decode_var and bytes_to_var both do). So bytes that don't even start
## like an encoded dictionary are refused before decoding, silently; only a
## dictionary hiding something unreadable (an object, a truncated value)
## reaches the decoder and logs one refusal. The connection that sent it is
## then closed, so a hostile phone costs one log line, not a flood.


## The low byte of an encoded value's first 4 bytes is its Variant type.
const TYPE_FIELD: int = 0xFF


func encode(message: ProtocolMessage) -> PackedByteArray:
	# Plain-English implementation:
	# 1. Return var_to_bytes of message.to_dict() (keys already sorted, so equal
	#    messages give equal bytes).
	return var_to_bytes(message.to_dict())


func decode(bytes: PackedByteArray) -> ProtocolMessage:
	# Plain-English implementation:
	# 1. Return null, silently, for fewer than 8 bytes or when the first 4 bytes'
	#    type field isn't TYPE_DICTIONARY.
	# 2. Read the value's size with decode_var_size(0, false) (objects refused);
	#    return null unless it is the whole byte string (no trailing garbage).
	#    Only then decode it with decode_var(0, false), so an unreadable value
	#    logs Godot's refusal once, not twice; return null unless it is a
	#    Dictionary.
	# 3. Return ProtocolMessage.from_dict of it (null when it isn't a message).
	if bytes.size() < 8 or (bytes.decode_u32(0) & TYPE_FIELD) != TYPE_DICTIONARY:
		return null
	if bytes.decode_var_size(0, false) != bytes.size():
		return null
	var value: Variant = bytes.decode_var(0, false)
	if typeof(value) != TYPE_DICTIONARY:
		return null
	return ProtocolMessage.from_dict(value)
