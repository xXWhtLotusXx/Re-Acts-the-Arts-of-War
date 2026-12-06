class_name AscensionFrenzyTrigger
extends TriggerCondition

## One of the Dancer's passives. Its behaviour is a Resource set in artist.tres.

@export var behaviour: CardEffect


func fires_on(_event: GameEvent, _state: GameState, _owner_player: int) -> bool:
	# Plain-English implementation:
	# 1. Fires on ARTIST_ASCENDED naming the owner (the Ascended side's passive: "When I Ascend").
	assert(false, "not implemented: step 2.4")
	return false


func triggered_behaviour() -> CardEffect:
	# Plain-English implementation:
	# 1. Return the behaviour set on this trigger in artist.tres.
	return behaviour
