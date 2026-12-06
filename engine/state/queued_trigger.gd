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
## The event that fired the passive, so its behaviour can read it when it
## resolves (EffectContext.triggering_event). Required. May carry private
## details, so views show it only as each viewer may see it.
var event: GameEvent


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Assert the event is set (every queued trigger was fired by one).
	# 2. Return the Artist id, the event's to_dict(), the passive index and the
	#    player, keys sorted.
	assert(event != null, "A queued trigger needs the event that fired it.")
	return {
		"artist_id": artist_id,
		"event": event.to_dict(),
		"passive_index": passive_index,
		"player": player,
	}


static func from_dict(data: Dictionary) -> QueuedTrigger:
	# Plain-English implementation:
	# 1. Create a queued trigger and copy the Artist id, the event (rebuilt with
	#    GameEvent.from_dict), the passive index and the player from `data`; a
	#    missing key fails rather than defaulting.
	var trigger: QueuedTrigger = QueuedTrigger.new()
	trigger.artist_id = data["artist_id"]
	trigger.event = GameEvent.from_dict(data["event"])
	trigger.passive_index = data["passive_index"]
	trigger.player = data["player"]
	return trigger
