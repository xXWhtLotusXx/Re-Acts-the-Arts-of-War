class_name Board
extends RefCounted

## The 5-wide, 6-deep Field Board: zone geometry plus everything that lives in a
## zone rather than on a unit (zone tokens such as Scales or Block tokens, and zone
## tiles such as Murals). Units themselves are kept in GameState.units.

const WIDTH: int = 5
const DEPTH: int = 6

## Tokens lying in zones: zone -> (token name -> count).
var zone_tokens: Dictionary[Vector2i, Dictionary]
## At most one zone tile per zone (rulebook): zone -> tile name.
var zone_tiles: Dictionary[Vector2i, StringName]


func contains_zone(zone: Vector2i) -> bool:
	# Plain-English implementation:
	# 1. True when 0 <= x < WIDTH and 0 <= y < DEPTH.
	assert(false, "not implemented: step 1.1")
	return false


## The zone one step away in `direction`, which may be off the board.
func zone_beyond(zone: Vector2i, direction: Direction.Kind) -> Vector2i:
	# Plain-English implementation:
	# 1. Return zone + Direction.offset(direction).
	assert(false, "not implemented: step 1.1")
	return Vector2i.ZERO


## The orthogonally touching zones that are on the board, in Direction order.
func adjacent_zones(zone: Vector2i) -> Array[Vector2i]:
	# Plain-English implementation:
	# 1. For each direction in Direction.all_in_order(), compute zone_beyond.
	# 2. Keep the ones contains_zone accepts; never include diagonals.
	assert(false, "not implemented: step 1.1")
	return []


## The starting zone marked with a star: middle column of the player's back row.
func start_zone_for(player: int) -> Vector2i:
	# Plain-English implementation:
	# 1. Player 0 (Player 1) starts at (2, 0); player 1 (Player 2) at (2, DEPTH - 1).
	assert(false, "not implemented: step 1.1")
	return Vector2i.ZERO


## Every zone on the board in reading order (row 0 left to right, then row 1...).
## Used wherever the engine offers a zone question, so option order is fixed.
func all_zones_in_order() -> Array[Vector2i]:
	# Plain-English implementation:
	# 1. For y in 0..DEPTH-1, for x in 0..WIDTH-1, append Vector2i(x, y).
	assert(false, "not implemented: step 1.1")
	return []


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Serialize zone_tokens and zone_tiles with zones sorted in reading order
	#    and token names sorted, dropping zones whose token counts are all zero.
	assert(false, "not implemented: step 1.1")
	return {}


static func from_dict(data: Dictionary) -> Board:
	# Plain-English implementation:
	# 1. Rebuild both dictionaries from `data`; assert on a missing key.
	assert(false, "not implemented: step 1.1")
	return null
