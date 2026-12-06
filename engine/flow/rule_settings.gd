class_name RuleSettings
extends RefCounted

## Match options that are not card data. Both fields are set in the constructor;
## there are no defaults (nothing left to imagination).

enum FirstPlayerSelection {
	## Seeded coin flip, as in tournaments (ruling Q4).
	COIN_FLIP,
	PLAYER_ONE,
	PLAYER_TWO,
}

var first_player_selection: FirstPlayerSelection


func _init(selection: FirstPlayerSelection) -> void:
	# Plain-English implementation:
	# 1. Keep how the first player is selected.
	first_player_selection = selection
