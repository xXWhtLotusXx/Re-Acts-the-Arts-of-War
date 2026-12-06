extends GutTest

## Requirements for Field Board geometry (step 1.1).


# Requirement: the board is 5 zones wide and 6 deep.
func test_board_contains_exactly_thirty_zones() -> void:
	# Given a board
	var board: Board = Board.new()
	# When every zone is listed in order
	var zones: Array[Vector2i] = board.all_zones_in_order()
	# Then there are 30, from (0, 0) to (4, 5), in reading order
	assert_eq(zones.size(), 30, "The Field Board should have 30 zones.")
	assert_eq(zones[0], Vector2i(0, 0), "Reading order should start at (0, 0).")
	assert_eq(zones[1], Vector2i(1, 0), "Reading order should run along a row first.")
	assert_eq(zones[29], Vector2i(4, 5), "Reading order should end at (4, 5).")
	# And (5, 0), (0, 6) and (-1, 0) are not on the board
	assert_false(board.contains_zone(Vector2i(5, 0)), "Column 5 should be off the board.")
	assert_false(board.contains_zone(Vector2i(0, 6)), "Row 6 should be off the board.")
	assert_false(board.contains_zone(Vector2i(-1, 0)), "Column -1 should be off the board.")


# Requirement: adjacency is orthogonal only, never diagonal (rulebook).
func test_adjacent_zones_are_orthogonal_and_on_the_board() -> void:
	# Given a board
	var board: Board = Board.new()
	# When the adjacent zones of (2, 3), (0, 0) and (4, 5) are listed
	# Then (2, 3) has 4, in direction order; the corners have 2 each
	assert_eq(board.adjacent_zones(Vector2i(2, 3)),
			[Vector2i(2, 4), Vector2i(2, 2), Vector2i(1, 3), Vector2i(3, 3)] as Array[Vector2i],
			"A middle zone should have its four orthogonal neighbours, in direction order.")
	assert_eq(board.adjacent_zones(Vector2i(0, 0)),
			[Vector2i(0, 1), Vector2i(1, 0)] as Array[Vector2i],
			"Corner (0, 0) should have two neighbours.")
	assert_eq(board.adjacent_zones(Vector2i(4, 5)),
			[Vector2i(4, 4), Vector2i(3, 5)] as Array[Vector2i],
			"Corner (4, 5) should have two neighbours.")
	# And no diagonal zone is ever included
	assert_false(board.adjacent_zones(Vector2i(2, 3)).has(Vector2i(3, 4)),
			"A diagonal zone should never count as adjacent.")


# Requirement: each player starts on the star in the middle of their back row.
func test_start_zones_are_the_middle_of_each_back_row() -> void:
	# Given a board
	var board: Board = Board.new()
	# Then Player 1 starts at (2, 0) and Player 2 at (2, 5)
	assert_eq(board.start_zone_for(0), Vector2i(2, 0), "Player 1 should start at (2, 0).")
	assert_eq(board.start_zone_for(1), Vector2i(2, 5), "Player 2 should start at (2, 5).")
