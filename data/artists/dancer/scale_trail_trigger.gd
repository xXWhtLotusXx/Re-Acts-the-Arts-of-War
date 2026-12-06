class_name ScaleTrailTrigger
extends TriggerCondition

## One of the Dancer's passives. Its behaviour is a Resource set in artist.tres.

@export var behaviour: CardEffect


func fires_on(event: GameEvent, state: GameState, owner_player: int) -> bool:
	# Plain-English implementation:
	# 1. Fires when the owner's Dancer unit moved or was moved: a UNIT_MOVED event for it (a move, jump or teleport) or a UNITS_SWAPPED event involving it, whoever caused it ("Whenever I move or am moved").
	var dancer: int = _artist_unit_of(state, owner_player)
	if dancer == -1:
		return false
	if event.kind == GameEvent.Kind.UNIT_MOVED:
		return event.public_details["unit_id"] == dancer
	if event.kind == GameEvent.Kind.UNITS_SWAPPED:
		return event.public_details["first_unit_id"] == dancer or event.public_details["second_unit_id"] == dancer
	return false


func triggered_behaviour() -> CardEffect:
	# Plain-English implementation:
	# 1. Return the behaviour set on this trigger in artist.tres.
	return behaviour


## The owner's Artist unit in `state`, or -1 when it isn't on the board.
func _artist_unit_of(state: GameState, owner_player: int) -> int:
	# Plain-English implementation:
	# 1. Return the id of the unit `owner_player` owns whose kind is ARTIST.
	# 2. Return -1 when there is none.
	for unit_id: int in state.units:
		var candidate: Unit = state.units[unit_id]
		if candidate.owner_player == owner_player and candidate.kind == Unit.Kind.ARTIST:
			return unit_id
	return -1
