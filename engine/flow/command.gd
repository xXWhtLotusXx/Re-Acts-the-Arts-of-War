class_name Command
extends RefCounted

## A player's answer to the pending question: which question, and which of its
## options, by index. Commands carry no values of their own, so any accepted
## command is legal by construction (decision C). On the network, the player is
## taken from the connection that sent the command, not from this field.

var player: int
var choice_id: int
var option_index: int


func _init(answering_player: int, answered_choice_id: int, chosen_option_index: int) -> void:
	# Plain-English implementation:
	# 1. Keep the answering player, the answered choice id and the chosen option index.
	player = answering_player
	choice_id = answered_choice_id
	option_index = chosen_option_index


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return {"choice_id", "option_index", "player"}.
	return {
		"choice_id": choice_id,
		"option_index": option_index,
		"player": player,
	}


static func from_dict(data: Dictionary) -> Command:
	# Plain-English implementation:
	# 1. Copy the three integers; a missing key stops with a script error.
	return Command.new(data["player"], data["choice_id"], data["option_index"])
