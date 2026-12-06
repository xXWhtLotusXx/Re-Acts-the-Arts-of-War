class_name ThirdScaleTrigger
extends TriggerCondition

## One of the Dancer's passives. Its behaviour is a Resource set in artist.tres.

@export var behaviour: CardEffect


func fires_on(event: GameEvent, state: GameState, _owner_player: int) -> bool:
	# Plain-English implementation:
	# 1. Fires on TOKENS_ADDED of Scale to a zone that now holds 3 or more Scales ("When a zone has 3 Scales"), on any turn, from any cause.
	if event.kind != GameEvent.Kind.TOKENS_ADDED or not event.public_details.has("zone"):
		return false
	if event.public_details["token"] != DancerMoves.SCALE:
		return false
	var zone: Vector2i = event.public_details["zone"]
	return state.board.zone_tokens.has(zone) and state.board.zone_tokens[zone].get(DancerMoves.SCALE, 0) >= 3


func triggered_behaviour() -> CardEffect:
	# Plain-English implementation:
	# 1. Return the behaviour set on this trigger in artist.tres.
	return behaviour
