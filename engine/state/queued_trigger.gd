class_name QueuedTrigger
extends RefCounted

## A passive that fired on an event the phase rules produced (a turn starting or
## ending, a draw, an Ascension in the Masterpiece phase) and is waiting to
## resolve. Passives that fire inside a card effect resolve at once instead,
## nested in that effect's run. Plain data.

var player: int
## The Artist whose passive fired. If the player's Artist sheet has changed by the
## time the trigger resolves, passive_index no longer means the same passive.
var artist_id: StringName
var passive_index: int


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return the Artist id, passive index and player, keys sorted.
	return {
		"artist_id": artist_id,
		"passive_index": passive_index,
		"player": player,
	}


static func from_dict(data: Dictionary) -> QueuedTrigger:
	# Plain-English implementation:
	# 1. Create a queued trigger and copy the Artist id, passive index and player from
	#    `data`; a missing key fails rather than defaulting.
	var trigger: QueuedTrigger = QueuedTrigger.new()
	trigger.artist_id = data["artist_id"]
	trigger.passive_index = data["passive_index"]
	trigger.player = data["player"]
	return trigger
