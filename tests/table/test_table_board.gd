extends GutTest

## Requirements for the 3D board, card rows and camera (step 4.2).


func _new_table() -> TableSceneForTests:
	# Plain-English implementation:
	# 1. Add the real test table to the tree (freed after the test) and
	#    return it.
	var table: TableSceneForTests = TableSceneForTests.new()
	add_child_autofree(table)
	return table


# Requirement: each half of the board shows its owner's playmat (the user,
# 2026-12-06), the far one turned to face its player.
func test_each_half_shows_its_owners_mat() -> void:
	# Given the test table showing the first view of a Calligrapher (player 0)
	#   against Dancer (player 1) match
	var table: TableSceneForTests = _new_table()
	table.presenter.show_view(ScriptedTableMatch.new().first_view())
	var calligrapher_mat: Texture2D = table.visuals.artist_visuals(&"calligrapher").playmat
	var dancer_mat: Texture2D = table.visuals.artist_visuals(&"dancer").playmat
	# Then the near half shows the Calligrapher's playmat and the far half the
	#   Dancer's
	assert_eq(table.board.mats_shown(), [calligrapher_mat, dancer_mat] as Array[Texture2D], "Each half should show its owner's mat.")
	# And the far mat is turned half a turn from the near one
	var turns: Array[float] = table.board.mat_turns()
	assert_almost_eq(absf(turns[1] - turns[0]), PI, 0.001, "The far mat should face its player.")
	# And the two mats are different pictures
	assert_ne(calligrapher_mat, dancer_mat, "The two Artists' mats should differ.")


# Requirement: the board has 30 zones, 5 wide and 6 deep, each with its own
# place on the mats; player 0's back row is nearest the camera.
func test_every_zone_has_its_own_place_on_the_mats() -> void:
	# Given the playmat board
	var table: TableSceneForTests = _new_table()
	# When every zone's position is read
	var positions: Array[Vector3] = []
	for row: int in range(Board.DEPTH):
		for column: int in range(Board.WIDTH):
			positions.append(table.board.zone_position(Vector2i(column, row)))
	# Then the 30 positions are all different and one zone apart
	var distinct: Dictionary = {}
	for position: Vector3 in positions:
		distinct[position] = true
	assert_eq(distinct.size(), 30, "Every zone should have its own place.")
	assert_almost_eq(table.board.zone_position(Vector2i(1, 0)).distance_to(table.board.zone_position(Vector2i(0, 0))), 1.0, 0.001, "Neighbouring columns should be one zone apart.")
	assert_almost_eq(table.board.zone_position(Vector2i(0, 1)).distance_to(table.board.zone_position(Vector2i(0, 0))), 1.0, 0.001, "Neighbouring rows should be one zone apart.")
	# And row 0 is nearest the camera and row 5 farthest
	var camera_position: Vector3 = table.camera.camera().global_position
	assert_lt(camera_position.distance_to(table.board.zone_position(Vector2i(2, 0))), camera_position.distance_to(table.board.zone_position(Vector2i(2, 5))), "Player 0's back row should be nearest the camera.")
	# And each player's start zone sits on the middle line across the board
	assert_almost_eq(table.board.zone_position(Board.new().start_zone_for(0)).x, 0.0, 0.001, "Player 0 should start in the middle column.")
	assert_almost_eq(table.board.zone_position(Board.new().start_zone_for(1)).x, 0.0, 0.001, "Player 1 should start in the middle column.")
	# And the halves meet at the middle: rows 2 and 3 lie either side of it
	assert_gt(table.board.zone_position(Vector2i(0, 2)).z, 0.0, "Row 2 should be on the near mat.")
	assert_lt(table.board.zone_position(Vector2i(0, 3)).z, 0.0, "Row 3 should be on the far mat.")


# Requirement: a zone shows exactly the tokens it is given.
func test_a_zone_shows_exactly_the_tokens_it_is_given() -> void:
	# Given the playmat board
	var table: TableSceneForTests = _new_table()
	# When zone (2, 3) is shown 3 Scales and 1 Block, then 1 Scale
	table.board.show_zone_tokens(Vector2i(2, 3), {&"scale": 3, &"block": 1} as Dictionary[StringName, int])
	var first: Dictionary[StringName, int] = table.board.zone_tokens_shown(Vector2i(2, 3))
	table.board.show_zone_tokens(Vector2i(2, 3), {&"scale": 1} as Dictionary[StringName, int])
	# Then it shows 3 Scales and 1 Block, then just 1 Scale
	assert_eq(first, {&"scale": 3, &"block": 1} as Dictionary[StringName, int], "The zone should show what it was given.")
	assert_eq(table.board.zone_tokens_shown(Vector2i(2, 3)), {&"scale": 1} as Dictionary[StringName, int], "The zone should show only its new tokens.")
	# And a zone given none, or given zero of a kind, shows none
	table.board.show_zone_tokens(Vector2i(0, 0), {&"ink": 0} as Dictionary[StringName, int])
	assert_eq(table.board.zone_tokens_shown(Vector2i(0, 0)), {} as Dictionary[StringName, int], "A zone given no tokens should show none.")


# Requirement: the camera frames the whole board and both card rows, close
# enough that the board fills most of the screen (the user, 2026-12-06: "the
# board was very hard to see because it was too far from the camera").
func test_the_camera_frames_the_whole_table_closely() -> void:
	# Given the test table seen through a 1920 × 1080 screen, the TV's shape
	#   (the headless test window is square)
	var screen_viewport: SubViewport = SubViewport.new()
	screen_viewport.size = Vector2i(1920, 1080)
	add_child_autofree(screen_viewport)
	var table: TableSceneForTests = TableSceneForTests.new()
	screen_viewport.add_child(table)
	var points: Array[Vector3] = []
	for row: int in range(Board.DEPTH):
		for column: int in range(Board.WIDTH):
			points.append(table.board.zone_position(Vector2i(column, row)))
	for slot: int in range(TableCardRows.SLOT_COUNT):
		points.append(table.card_rows.chain_slot_position(slot + 1))
		points.append(table.card_rows.masterpiece_slot_position(slot))
	# When the camera frames the whole table
	var camera: Camera3D = table.camera.camera()
	var outside: Array[Vector3] = _points_outside_the_view(camera, points)
	# Then every zone and every chain and Masterpiece slot projects inside the
	#   viewport
	assert_eq(outside, [] as Array[Vector3], "The whole table should be in view.")
	# And the board's zones span most of the screen's height
	var screen: Rect2 = camera.get_viewport().get_visible_rect()
	var nearest_row: float = camera.unproject_position(table.board.zone_position(Vector2i(2, 0)) + Vector3(0.0, 0.0, 0.5)).y
	var farthest_row: float = camera.unproject_position(table.board.zone_position(Vector2i(2, 5)) - Vector3(0.0, 0.0, 0.5)).y
	assert_gt((nearest_row - farthest_row) / screen.size.y, 0.65, "The board should fill most of the screen's height.")


# Requirement: the card rows show the React Chain and the Masterpiece row as
# they are given, edged in their owners' colours.
func test_the_card_rows_show_the_chain_and_the_masterpiece_row() -> void:
	# Given the card rows
	var table: TableSceneForTests = _new_table()
	var face: Texture2D = table.visuals.artist_visuals(&"dancer").card_back
	# When chain slots 1 and 2 are shown cards of players 0 and 1, and
	#   Masterpiece slot 3 a card of player 1
	table.card_rows.show_chain_card(1, face, 0, Color.PURPLE)
	table.card_rows.show_chain_card(2, face, 1, Color.CYAN)
	table.card_rows.show_masterpiece_card(3, face, 1, Color.CYAN)
	# Then the chain shows {1: 0, 2: 1} and the Masterpiece row {3: 1}
	assert_eq(table.card_rows.chain_cards_shown(), {1: 0, 2: 1} as Dictionary[int, int], "The chain should show both cards.")
	assert_eq(table.card_rows.masterpiece_cards_shown(), {3: 1} as Dictionary[int, int], "The Masterpiece row should show its card.")
	# And after slot 2 resolves only slot 1 is left; after the chain is
	#   cleared it shows nothing, while the Masterpiece row keeps its card
	table.card_rows.remove_chain_card(2)
	assert_eq(table.card_rows.chain_cards_shown(), {1: 0} as Dictionary[int, int], "A resolved slot's card should leave the chain.")
	table.card_rows.clear_chain()
	assert_eq(table.card_rows.chain_cards_shown(), {} as Dictionary[int, int], "A cleared chain should show nothing.")
	assert_eq(table.card_rows.masterpiece_cards_shown(), {3: 1} as Dictionary[int, int], "Clearing the chain shouldn't touch the Masterpiece row.")


# Requirement: the Masterpiece cards lie turned sideways in one column,
# touching edge to edge with slot 0 nearest player 0, so a player's three cards
# in order join into one mural (the maintainer, 2026-12-06).
func test_masterpiece_cards_form_one_turned_column() -> void:
	# Given the card rows with slots 0 to 4 filled
	var table: TableSceneForTests = _new_table()
	var faces: Dictionary[int, Texture2D] = table.visuals.artist_visuals(&"dancer").masterpiece_faces
	for slot: int in range(TableCardRows.SLOT_COUNT):
		table.card_rows.show_masterpiece_card(slot, faces[slot % 3], 1, Color.CYAN)
	# When each slot's position is read
	var positions: Array[Vector3] = []
	for slot: int in range(TableCardRows.SLOT_COUNT):
		positions.append(table.card_rows.masterpiece_slot_position(slot))
	# Then they share one column left of the board, slot 0 nearest player 0
	for slot: int in range(1, positions.size()):
		assert_almost_eq(positions[slot].x, positions[0].x, 0.001, "The Masterpiece slots should form one column.")
		assert_lt(positions[slot].z, positions[slot - 1].z, "Each slot should lie further from player 0 than the one before.")
		# And neighbouring cards touch: the gap between turned cards (their
		#   short side, CARD_SIZE.x, runs along the column) is a hairline
		var gap: float = positions[slot - 1].z - positions[slot].z - TableCardRows.CARD_SIZE.x
		assert_between(gap, 0.0, 0.05, "Neighbouring Masterpiece cards should touch.")
	assert_lt(positions[0].x, table.board.zone_position(Vector2i(0, 0)).x, "The column should lie left of the board.")
	# And every card is turned a quarter turn, while chain cards are not
	for card: Node in table.card_rows.get_children():
		if card is Node3D and card.get_child_count() == 2 and absf((card as Node3D).position.x - positions[0].x) < 0.01:
			assert_almost_eq((card as Node3D).rotation.y, PI * 0.5, 0.001, "Masterpiece cards should lie turned sideways.")
	table.card_rows.show_chain_card(1, faces[0], 0, Color.PURPLE)
	for card: Node in table.card_rows.get_children():
		if card is Node3D and card.get_child_count() == 2 and absf((card as Node3D).position.x - TableCardRows.CHAIN_COLUMN_X) < 0.01:
			assert_almost_eq((card as Node3D).rotation.y, 0.0, 0.001, "Chain cards should lie upright.")


func _points_outside_the_view(camera: Camera3D, points: Array[Vector3]) -> Array[Vector3]:
	# Plain-English implementation:
	# 1. Return every point that is behind the camera or projects outside the
	#    viewport's rectangle.
	var screen: Rect2 = camera.get_viewport().get_visible_rect()
	var outside: Array[Vector3] = []
	for point: Vector3 in points:
		if camera.is_position_behind(point) or not screen.has_point(camera.unproject_position(point)):
			outside.append(point)
	return outside
