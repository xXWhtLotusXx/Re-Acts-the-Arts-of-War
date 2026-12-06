class_name AscensionFrenzyTrigger
extends TriggerCondition

## One of the Dancer's passives. Its behaviour is a Resource set in artist.tres.

@export var behaviour: CardEffect


func fires_on(event: GameEvent, _state: GameState, owner_player: int) -> bool:
	# Plain-English implementation:
	# 1. Fires on ARTIST_ASCENDED naming the owner (the Ascended side's passive: "When I Ascend").
	return event.kind == GameEvent.Kind.ARTIST_ASCENDED and event.public_details["player"] == owner_player


func triggered_behaviour() -> CardEffect:
	# Plain-English implementation:
	# 1. Return the behaviour set on this trigger in artist.tres.
	return behaviour
