extends GutTest

## Requirements for Field Board geometry (step 1.1).


# Requirement: the board is 5 zones wide and 6 deep.
func test_board_contains_exactly_thirty_zones() -> void:
	# Given a board
	# When every zone is listed in order
	# Then there are 30, from (0, 0) to (4, 5), in reading order
	# And (5, 0), (0, 6) and (-1, 0) are not on the board
	fail_test("not implemented: step 1.1")


# Requirement: adjacency is orthogonal only, never diagonal (rulebook).
func test_adjacent_zones_are_orthogonal_and_on_the_board() -> void:
	# Given a board
	# When the adjacent zones of (2, 3), (0, 0) and (4, 5) are listed
	# Then (2, 3) has 4, in direction order; the corners have 2 each
	# And no diagonal zone is ever included
	fail_test("not implemented: step 1.1")


# Requirement: each player starts on the star in the middle of their back row.
func test_start_zones_are_the_middle_of_each_back_row() -> void:
	# Given a board
	# Then Player 1 starts at (2, 0) and Player 2 at (2, 5)
	fail_test("not implemented: step 1.1")
