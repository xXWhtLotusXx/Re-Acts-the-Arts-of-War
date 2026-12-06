class_name ScaleTrailTrigger
extends TriggerCondition

## One of the Dancer's passives. Its behaviour is a Resource set in artist.tres.

@export var behaviour: CardEffect


func fires_on(_event: GameEvent, _state: GameState, _owner_player: int) -> bool:
	# Plain-English implementation:
	# 1. Fires when the owner's Dancer unit moved or was moved: a UNIT_MOVED event for it (a move, jump or teleport) or a UNITS_SWAPPED event involving it, whoever caused it ("Whenever I move or am moved").
	assert(false, "not implemented: step 2.4")
	return false


func triggered_behaviour() -> CardEffect:
	# Plain-English implementation:
	# 1. Return the behaviour set on this trigger in artist.tres.
	return behaviour
