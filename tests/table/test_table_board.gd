extends GutTest

## Requirements for the 3D board, card rows and camera (step 4.2).


# Requirement: each half of the board shows its owner's playmat (the user,
# 2026-12-06), the far one turned to face its player.
func test_each_half_shows_its_owners_mat() -> void:
	# Given the test table showing the first view of a Calligrapher (player 0)
	#   against Dancer (player 1) match
	# Then the near half shows the Calligrapher's playmat and the far half the
	#   Dancer's
	# And the far mat is turned half a turn from the near one
	# And the near half does not show the Dancer's mat
	fail_test("not implemented: step 4.2")


# Requirement: the board has 30 zones, 5 wide and 6 deep, each with its own
# place on the mats; player 0's back row is nearest the camera.
func test_every_zone_has_its_own_place_on_the_mats() -> void:
	# Given the playmat board
	# When every zone's position is read
	# Then the 30 positions are all different and evenly spaced
	# And row 0 is nearest the camera and row 5 farthest
	# And each player's start zone (Board.start_zone_for) is in the middle
	#   column of their own back row
	fail_test("not implemented: step 4.2")


# Requirement: a zone shows exactly the tokens it is given.
func test_a_zone_shows_exactly_the_tokens_it_is_given() -> void:
	# Given the playmat board
	# When zone (2, 3) is shown 3 Scales and 1 Block, then 1 Scale
	# Then it shows 3 Scales and 1 Block, then just 1 Scale
	# And a zone given no tokens shows none
	fail_test("not implemented: step 4.2")


# Requirement: the camera frames the whole board and both card rows, and
# leaning in keeps the whole board in view.
func test_the_camera_keeps_the_whole_table_in_view() -> void:
	# Given the test table
	# When the camera frames the whole table, and again after leaning towards
	#   zone (4, 5)
	# Then every zone's position and every chain and Masterpiece slot projects
	#   inside the viewport
	fail_test("not implemented: step 4.2")


# Requirement: the card rows show the React Chain and the Masterpiece row as
# they are given, edged in their owners' colours.
func test_the_card_rows_show_the_chain_and_the_masterpiece_row() -> void:
	# Given the card rows
	# When chain slots 1 and 2 are shown cards of players 0 and 1, and
	#   Masterpiece slot 3 a card of player 1
	# Then the chain shows {1: 0, 2: 1} and the Masterpiece row {3: 1}
	# And after the chain is cleared it shows nothing, while the Masterpiece
	#   row keeps its card
	fail_test("not implemented: step 4.2")
