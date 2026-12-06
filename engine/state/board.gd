class_name Board
extends RefCounted

## The 5-wide, 6-deep Field Board: zone geometry plus everything that lives in a
## zone rather than on a unit (zone tokens such as Scales or Block tokens, and zone
## tiles such as Murals). Units themselves are kept in GameState.units.

const WIDTH: int = 5
const DEPTH: int = 6

## Tokens lying in zones: zone -> (token name -> count). A missing zone or name
## means 0; zero counts are not saved.
var zone_tokens: Dictionary[Vector2i, Dictionary]
## At most one zone tile per zone (rulebook): zone -> tile name.
var zone_tiles: Dictionary[Vector2i, StringName]


func contains_zone(zone: Vector2i) -> bool:
	# Plain-English implementation:
	# 1. True when 0 <= x < WIDTH and 0 <= y < DEPTH.
	return zone.x >= 0 and zone.x < WIDTH and zone.y >= 0 and zone.y < DEPTH


## The zone one step away in `direction`, which may be off the board.
func zone_beyond(zone: Vector2i, direction: Direction.Kind) -> Vector2i:
	# Plain-English implementation:
	# 1. Return zone + Direction.offset(direction).
	return zone + Direction.offset(direction)


## The orthogonally touching zones that are on the board, in Direction order.
func adjacent_zones(zone: Vector2i) -> Array[Vector2i]:
	# Plain-English implementation:
	# 1. For each direction in Direction.all_in_order(), compute zone_beyond.
	# 2. Keep the ones contains_zone accepts; never include diagonals.
	var adjacent: Array[Vector2i] = []
	for direction: Direction.Kind in Direction.all_in_order():
		var neighbour: Vector2i = zone_beyond(zone, direction)
		if contains_zone(neighbour):
			adjacent.append(neighbour)
	return adjacent


## The starting zone marked with a star: middle column of the player's back row.
func start_zone_for(player: int) -> Vector2i:
	# Plain-English implementation:
	# 1. Player 0 (Player 1) starts at (2, 0); player 1 (Player 2) at (2, DEPTH - 1).
	assert(player == 0 or player == 1, "Players are 0 (Player 1) and 1 (Player 2).")
	return Vector2i(2, 0) if player == 0 else Vector2i(2, DEPTH - 1)


## Every zone on the board in reading order (row 0 left to right, then row 1...).
## Used wherever the engine offers a zone question, so option order is fixed.
func all_zones_in_order() -> Array[Vector2i]:
	# Plain-English implementation:
	# 1. For y in 0..DEPTH-1, for x in 0..WIDTH-1, append Vector2i(x, y).
	var zones: Array[Vector2i] = []
	for row: int in range(DEPTH):
		for column: int in range(WIDTH):
			zones.append(Vector2i(column, row))
	return zones


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Walk the zones in reading order.
	# 2. For each zone with tokens, copy its token counts with names sorted,
	#    skipping zero counts; save the zone only if any count remains.
	# 3. Save each zone's tile, if it has one.
	# 4. Return {"zone_tiles", "zone_tokens"}.
	var saved_tokens: Dictionary = {}
	var saved_tiles: Dictionary = {}
	for zone: Vector2i in all_zones_in_order():
		if zone_tokens.has(zone):
			var tokens_in_zone: Dictionary = zone_tokens[zone]
			var sorted_counts: Dictionary = {}
			for token_name: StringName in KeyOrder.sorted_keys(tokens_in_zone):
				if tokens_in_zone[token_name] != 0:
					sorted_counts[token_name] = tokens_in_zone[token_name]
			if not sorted_counts.is_empty():
				saved_tokens[zone] = sorted_counts
		if zone_tiles.has(zone):
			saved_tiles[zone] = zone_tiles[zone]
	return {
		"zone_tiles": saved_tiles,
		"zone_tokens": saved_tokens,
	}


static func from_dict(data: Dictionary) -> Board:
	# Plain-English implementation:
	# 1. Rebuild both dictionaries from `data`; a missing key stops with a script error.
	var board: Board = Board.new()
	var saved_tokens: Dictionary = data["zone_tokens"]
	for zone: Vector2i in saved_tokens:
		board.zone_tokens[zone] = (saved_tokens[zone] as Dictionary).duplicate()
	var saved_tiles: Dictionary = data["zone_tiles"]
	for zone: Vector2i in saved_tiles:
		board.zone_tiles[zone] = saved_tiles[zone]
	return board
