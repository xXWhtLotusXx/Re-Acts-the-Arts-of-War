extends GutTest

## Requirements for driving the table from the table's view and events (step
## 4.2): the smoke test of the plan's verification.

const TABLE_SCRIPTS_FOLDER: String = "res://table/"
const COMPOSITION_ROOT: String = "res://table/table_composition_root.gd"
const GAME_STATE_NAMES: String = r"\b(GameState|MatchSession|RulesEngine)\b|\bview_for\s*\("

var _scanner: SourceScanner = SourceScanner.new()


func _new_table() -> TableSceneForTests:
	# Plain-English implementation:
	# 1. Add the real test table to the tree (freed after the test) and
	#    return it.
	var table: TableSceneForTests = TableSceneForTests.new()
	add_child_autofree(table)
	return table


func _assert_table_matches(table: TableSceneForTests, view: GameView) -> void:
	# Plain-English implementation:
	# 1. Every unit in the view stands in its zone, exhausted or not as the
	#    view says, and no other character stands on the board.
	# 2. Every zone shows the view's tokens.
	# 3. The card rows show the view's chain and Masterpiece row.
	var state: Dictionary = view.visible_state
	var standing: Dictionary[Vector2i, CharacterPresentation] = table.characters_by_zone()
	var units: Dictionary = state["units"]
	assert_eq(standing.size(), units.size(), "Exactly one character should stand per unit.")
	for unit_id: int in units:
		var zone: Vector2i = units[unit_id]["zone"]
		assert_true(standing.has(zone), "A character should stand in zone %s." % zone)
		if standing.has(zone):
			var standee: StandeePresentation = standing[zone] as StandeePresentation
			assert_eq(standee.is_shown_exhausted(), units[unit_id]["is_exhausted"], "The character in %s should be exhausted as the view says." % zone)
			var expected_tokens: Dictionary[StringName, int] = {}
			expected_tokens.assign(units[unit_id]["tokens"])
			assert_eq(standee.tokens_shown(), expected_tokens, "The character in %s should carry the view's tokens." % zone)
			var is_ascended_artist: bool = units[unit_id]["kind"] == Unit.Kind.ARTIST and state["players"][units[unit_id]["owner_player"]]["is_ascended"]
			assert_eq(standee.is_shown_ascended(), is_ascended_artist, "The character in %s should glow only if it is an Ascended Artist." % zone)
	var zone_tokens: Dictionary = state["board"]["zone_tokens"]
	for column: int in range(Board.WIDTH):
		for row: int in range(Board.DEPTH):
			var zone: Vector2i = Vector2i(column, row)
			var expected: Dictionary[StringName, int] = {}
			expected.assign(zone_tokens.get(zone, {}))
			assert_eq(table.board.zone_tokens_shown(zone), expected, "Zone %s should show the view's tokens." % zone)
	var zone_tiles: Dictionary = state["board"]["zone_tiles"]
	for column: int in range(Board.WIDTH):
		for row: int in range(Board.DEPTH):
			var zone: Vector2i = Vector2i(column, row)
			assert_eq(table.board.zone_tile_shown(zone), zone_tiles.get(zone, &""), "Zone %s should show the view's tile." % zone)
	var artist_of_player: Array[StringName] = []
	for player: Dictionary in state["players"]:
		artist_of_player.append(player["artist_id"])
	var expected_chain: Dictionary[int, int] = {}
	var expected_chain_faces: Dictionary[int, Texture2D] = {}
	for slot: Dictionary in state["chain"]["slots"]:
		expected_chain[slot["index"]] = slot["owner_player"]
		var owner_visuals: ArtistVisuals = table.visuals.artist_visuals(artist_of_player[slot["owner_player"]])
		expected_chain_faces[slot["index"]] = owner_visuals.card_faces.get(slot["source"]["card_id"], owner_visuals.card_back)
	assert_eq(table.card_rows.chain_cards_shown(), expected_chain, "The chain should match the view.")
	assert_eq(table.card_rows.chain_faces_shown(), expected_chain_faces, "Each chain slot should show its own card's face.")
	var expected_masterpiece: Dictionary[int, int] = {}
	var expected_masterpiece_faces: Dictionary[int, Texture2D] = {}
	var owners: Array = state["masterpiece"]["slot_owner"]
	var positions: Array = state["masterpiece"]["slot_card_position"]
	for slot: int in range(owners.size()):
		if owners[slot] != MasterpieceZone.EMPTY:
			expected_masterpiece[slot] = owners[slot]
			expected_masterpiece_faces[slot] = table.visuals.artist_visuals(artist_of_player[owners[slot]]).masterpiece_faces[positions[slot]]
	assert_eq(table.card_rows.masterpiece_cards_shown(), expected_masterpiece, "The Masterpiece row should match the view.")
	assert_eq(table.card_rows.masterpiece_faces_shown(), expected_masterpiece_faces, "Each Masterpiece slot should show its owner's card for its position.")
	# And every character left on the board belongs to a unit: removed ones
	#   are on their way out
	var characters_kept: int = table.characters.get_children().filter(func(child: Node) -> bool: return not child.is_queued_for_deletion()).size()
	assert_eq(characters_kept, units.size(), "Removed characters should be freed.")


# Requirement: a whole scripted match, presented event by event, drains, and
# the table then shows exactly the final view.
func test_a_scripted_match_drains_and_the_table_matches_the_final_view() -> void:
	# Given the test table and a live scripted Calligrapher against Dancer
	#   match (the first golden seed)
	var table: TableSceneForTests = _new_table()
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	var camera_at_start: Transform3D = table.camera.camera().global_transform
	# When the match is played through the presenter to its end
	var answers: int = game.play_through(table.presenter)
	# Then the presenter went idle after every answer, and the match ended
	assert_gt(answers, 0, "The presenter should go idle after every answer.")
	assert_eq(game.table.coordinator.stage(), MatchCoordinator.Stage.FINISHED, "The scripted match should reach its end.")
	assert_true(table.presenter.is_idle(), "The presenter should be idle at the end.")
	# And the table shows exactly the final view
	_assert_table_matches(table, game.view())
	# And the camera never moved (the user found a moving camera "very rough to
	#   watch")
	assert_true(table.camera.camera().global_transform.is_equal_approx(camera_at_start), "The camera should hold still through the whole match.")


# Requirement: the events alone, with no view to settle on, leave the table
# showing exactly the final view, so the screen is right while it plays, not
# only after each settle.
func test_the_events_alone_show_the_match_correctly() -> void:
	# Given the test table and a live scripted match (the first golden seed)
	var table: TableSceneForTests = _new_table()
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	# When every answer's events are presented with no view to settle on
	var answers: int = game.play_through_events_only(table.presenter)
	# Then the presenter went idle after each answer
	assert_gt(answers, 0, "The presenter should go idle after every answer.")
	# And the table shows exactly the final view
	_assert_table_matches(table, game.view())


# Requirement: a new match shown at once leaves nothing of the last one on
# the table (after "End the paused match", say).
func test_a_new_match_leaves_nothing_of_the_last_one() -> void:
	# Given the test table showing a match 120 answers in, with cards in the
	#   rows and the Masterpiece row
	var table: TableSceneForTests = _new_table()
	var old_game: ScriptedTableMatch = ScriptedTableMatch.new()
	table.presenter.show_view(old_game.first_view())
	old_game.play_answers(table.presenter, 120)
	# When the first view of a new match, on another seed, is shown at once
	var new_game: ScriptedTableMatch = ScriptedTableMatch.new(20261311)
	table.presenter.show_view(new_game.first_view())
	# Then the table shows exactly the new match's view and nothing more
	assert_true(table.presenter.is_idle(), "Nothing of the old match should be left to animate.")
	_assert_table_matches(table, new_game.first_view())
	assert_null(table.announcements.card_shown(), "No played card of the old match should stay up.")


# Requirement: a view shown at once (the first view, or after a reload)
# settles with no animation left.
func test_a_view_shown_at_once_needs_no_animation() -> void:
	# Given the test table and a scripted match 40 answers in
	var table: TableSceneForTests = _new_table()
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	for answer_index: int in range(40):
		game.answer_once()
	game.take_events()
	# When its view is shown at once
	table.presenter.show_view(game.view())
	# Then the presenter is idle without advancing
	assert_true(table.presenter.is_idle(), "Showing a view at once should leave nothing to animate.")
	# And the units, tokens and card rows match that view
	_assert_table_matches(table, game.view())


# Requirement: the presenter shows events one at a time; the next waits for
# the motions of the one before.
func test_events_are_shown_one_at_a_time() -> void:
	# Given the test table showing a match's first view
	var table: TableSceneForTests = _new_table()
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	table.presenter.show_view(game.first_view())
	# When answers are given until one moves a unit, and its events are
	#   presented
	var moved: bool = false
	var events: Array[GameEvent] = []
	while not moved and game.answer_once():
		events = game.take_events()
		moved = events.any(func(event: GameEvent) -> bool: return event.kind == GameEvent.Kind.UNIT_MOVED)
		if not moved:
			table.presenter.show_view(game.view())
	assert_true(moved, "The scripted match should move a unit.")
	table.presenter.present(events, game.view())
	# Then the presenter is not idle after one frame
	table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
	assert_false(table.presenter.is_idle(), "A move should take more than one frame to show.")
	# And it is idle once enough frames have passed
	var frames: int = 0
	while not table.presenter.is_idle() and frames < ScriptedTableMatch.MOST_FRAMES_PER_ANSWER:
		table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
		frames += 1
	assert_true(table.presenter.is_idle(), "The presenter should finish showing the move.")
	_assert_table_matches(table, game.view())


# Requirement: the table's code sees only the table's view and events: it
# never reads the game state, the session or another player's view (vetting
# rule V22).
func test_table_code_never_reads_the_game_state() -> void:
	# Given every script under table/ except the composition root
	var scanned: Array[String] = []
	for path: String in _scanner.scripts_under(TABLE_SCRIPTS_FOLDER, []):
		if path != COMPOSITION_ROOT:
			scanned.append(path)
	assert_true(scanned.has("res://table/presentation/animated_match_presenter.gd"), "The scan should reach the presenter.")
	# When each is searched (comments and quoted text left out) for
	#   GameState, MatchSession, RulesEngine and view_for(
	var names: RegEx = RegEx.create_from_string(GAME_STATE_NAMES)
	var findings: Array[String] = []
	for path: String in scanned:
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		for line_index: int in range(lines.size()):
			var found: RegExMatch = names.search(_scanner.code_only(lines[line_index]))
			if found != null:
				findings.append("%s:%d mentions %s" % [path, line_index + 1, found.get_string()])
	# Then nothing is found, and each finding names the file and line
	assert_eq(findings, [] as Array[String], "Table code should read only the table's view and events.")
