class_name DancerMoves
extends Resource

## The pieces several of the Dancer's cards and passives share. They hold the
## one instance in pieces/dancer_moves.tres as a constant; like a card effect it
## keeps nothing between calls (no variables).

const SCALE: StringName = &"scale"
const FRENZY: StringName = &"frenzy"
## His Dancing Fish, in the order a summon takes the first free one (ruling R29).
const DANCING_FISH: Array[StringName] = [
	&"dancer.dancing_fish_golden",
	&"dancer.dancing_fish_magenta",
	&"dancer.dancing_fish_cyan",
]


## "**Jump** once in any direction": asks for one of `directions`, then jumps
## `unit_id` that way. Returns the direction chosen.
func jump_in_a_chosen_direction(context: EffectContext, unit_id: int, directions: Array[Direction.Kind]) -> Direction.Kind:
	# Plain-English implementation:
	# 1. Ask the controlling player to choose one of `directions` (blocked ones
	#    included: a choice may fail).
	# 2. Jump the unit once that way (it fails with nowhere to land) and return
	#    the direction.
	var direction: Direction.Kind = context.choose_direction_among(context.controlling_player(), directions, "Jump which way?")
	context.jump_unit(unit_id, direction)
	return direction


## Where a Jump from `from_zone` in `direction` would land: the first empty
## zone that way, skipping occupied ones (rulebook). Returns `from_zone` itself
## when the board edge comes first (the Jump would fail).
func landing_zone_of_a_jump(context: EffectContext, from_zone: Vector2i, direction: Direction.Kind) -> Vector2i:
	# Plain-English implementation:
	# 1. Step from `from_zone` in `direction` while the zone is on the board and
	#    occupied.
	# 2. Return the first empty zone reached, or `from_zone` at the edge.
	var board: Board = context.board()
	var zone: Vector2i = board.zone_beyond(from_zone, direction)
	while board.contains_zone(zone) and context.unit_in_zone(zone) != -1:
		zone = board.zone_beyond(zone, direction)
	return zone if board.contains_zone(zone) else from_zone


## The direction pointing the other way.
func opposite_of(direction: Direction.Kind) -> Direction.Kind:
	# Plain-English implementation:
	# 1. Return the direction whose offset is the negative of this one's.
	for candidate: Direction.Kind in Direction.all_in_order():
		if Direction.offset(candidate) == -Direction.offset(direction):
			return candidate
	assert(false, "Every direction has an opposite.")
	return direction


## The direction that leads from `from_zone` straight towards `to_zone`, which
## must share its row or column.
func direction_towards(from_zone: Vector2i, to_zone: Vector2i) -> Direction.Kind:
	# Plain-English implementation:
	# 1. Return the direction whose offset is the sign of the step between them.
	var step: Vector2i = (to_zone - from_zone).sign()
	for candidate: Direction.Kind in Direction.all_in_order():
		if Direction.offset(candidate) == step:
			return candidate
	assert(false, "%s and %s don't share a row or column." % [from_zone, to_zone])
	return Direction.Kind.TOWARD_PLAYER_TWO
