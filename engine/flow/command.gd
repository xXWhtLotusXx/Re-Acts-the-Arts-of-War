class_name Command
extends RefCounted

## A player's answer to the pending question: which question, and which of its
## options, by index. Commands carry no values of their own, so any accepted
## command is legal by construction (decision C). On the network, the player is
## taken from the connection that sent the command, not from this field.

var player: int
var choice_id: int
var option_index: int


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return {"choice_id", "option_index", "player"}.
	assert(false, "not implemented: step 1.2")
	return {}


static func from_dict(data: Dictionary) -> Command:
	# Plain-English implementation:
	# 1. Copy the three integers; assert on a missing key.
	assert(false, "not implemented: step 1.2")
	return null
