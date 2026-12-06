class_name SeatAnswer
extends RefCounted

## An answer as a seat gives it: which question and which option. It has no
## player on purpose: the table makes the Command with the seat's own player, so
## a phone can never answer for the other seat. Plain data.

var choice_id: int
var option_index: int


func _init(answered_choice_id: int, chosen_option_index: int) -> void:
	# Plain-English implementation:
	# 1. Keep the question's id and the chosen option's index.
	choice_id = answered_choice_id
	option_index = chosen_option_index
