class_name MatchSetup
extends RefCounted

## Everything needed to start a match. Together with the list of answers, this
## fully defines a match: replaying it reproduces every state exactly.

var player_one_artist_id: StringName
var player_two_artist_id: StringName
var random_seed: int
var settings: RuleSettings


func _init(
		first_artist_id: StringName,
		second_artist_id: StringName,
		match_seed: int,
		match_settings: RuleSettings) -> void:
	player_one_artist_id = first_artist_id
	player_two_artist_id = second_artist_id
	random_seed = match_seed
	settings = match_settings


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return the artist ids, random_seed and first_player_selection, keys sorted.
	assert(false, "not implemented: step 1.2")
	return {}
