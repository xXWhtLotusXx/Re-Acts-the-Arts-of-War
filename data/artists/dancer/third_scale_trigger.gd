class_name ThirdScaleTrigger
extends TriggerCondition

## One of the Dancer's passives. Its behaviour is a Resource set in artist.tres.

@export var behaviour: CardEffect


func fires_on(_event: GameEvent, _state: GameState, _owner_player: int) -> bool:
	# Plain-English implementation:
	# 1. Fires on TOKENS_ADDED of Scale to a zone that now holds 3 or more Scales ("When a zone has 3 Scales"), on any turn, from any cause.
	assert(false, "not implemented: step 2.4")
	return false


func triggered_behaviour() -> CardEffect:
	# Plain-English implementation:
	# 1. Return the behaviour set on this trigger in artist.tres.
	return behaviour
