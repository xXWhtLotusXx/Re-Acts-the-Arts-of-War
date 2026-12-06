class_name Direction
extends RefCounted

## The four orthogonal directions on the Field Board. Movement and adjacency are
## never diagonal (rulebook). Board coordinates: x is the column (0..4, left to
## right from Player 1's seat), y is the row (0..5, from Player 1's back row
## toward Player 2's back row).
enum Kind {
	TOWARD_PLAYER_TWO,
	TOWARD_PLAYER_ONE,
	LEFT,
	RIGHT,
}


## The one-zone offset for a direction.
static func offset(direction: Kind) -> Vector2i:
	# Plain-English implementation:
	# 1. TOWARD_PLAYER_TWO is (0, +1), TOWARD_PLAYER_ONE is (0, -1).
	# 2. LEFT is (-1, 0), RIGHT is (+1, 0).
	# 3. Use a match statement over every enum value so a new value fails loudly.
	match direction:
		Kind.TOWARD_PLAYER_TWO:
			return Vector2i(0, 1)
		Kind.TOWARD_PLAYER_ONE:
			return Vector2i(0, -1)
		Kind.LEFT:
			return Vector2i(-1, 0)
		Kind.RIGHT:
			return Vector2i(1, 0)
	assert(false, "Direction %d has no offset." % direction)
	return Vector2i.ZERO


## Every direction, in enum order. Used wherever the engine offers a direction
## question, so the option order is always the same.
static func all_in_order() -> Array[Kind]:
	# Plain-English implementation:
	# 1. Return [TOWARD_PLAYER_TWO, TOWARD_PLAYER_ONE, LEFT, RIGHT].
	return [Kind.TOWARD_PLAYER_TWO, Kind.TOWARD_PLAYER_ONE, Kind.LEFT, Kind.RIGHT]
