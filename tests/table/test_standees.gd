extends GutTest

## Requirements for the characters as standees (step 4.3).

const TABLE_SCRIPTS_FOLDER: String = "res://table/"
## The composition root and the classes that are the presentations or make
## them may name them; nothing else may.
const ALLOWED_TO_NAME_PRESENTATIONS: Array[String] = [
	"res://table/table_composition_root.gd",
	"res://table/presentation/standee_presentation.gd",
	"res://table/presentation/standee_presentation_factory.gd",
	"res://table/presentation/scene_visual_effect_player.gd",
]
const PRESENTATION_NAMES: String = r"\b(StandeePresentation|SceneVisualEffectPlayer|AnimatedModelPresentation)\b|\.tscn\b"

var _scanner: SourceScanner = SourceScanner.new()
var _catalog: CardCatalog = ResourceCardCatalog.new(TableSceneForTests.ARTISTS)
var _visuals: VisualsCatalog = ResourceVisualsCatalog.new(TableSceneForTests.ARTISTS)


func _new_standee(definition_id: StringName, artist_id: StringName) -> StandeePresentation:
	# Plain-English implementation:
	# 1. Make the unit's standee through the real factory, add it to the tree
	#    (freed after the test) and return it.
	var standee: StandeePresentation = StandeePresentationFactory.new(_visuals).create(definition_id, artist_id) as StandeePresentation
	add_child_autofree(standee)
	return standee


# Requirement: every unit an implemented Artist can put on the board has
# standee art, front and back (vetting rule V24).
func test_every_unit_has_standee_art() -> void:
	# Given the Calligrapher's and the Dancer's visuals and card data
	var missing: Array[String] = []
	for artist_id: StringName in TableSceneForTests.ARTISTS:
		var standees: Dictionary[StringName, StandeeArt] = _visuals.artist_visuals(artist_id).standees
		# When each Artist's own unit and every Summon in their summon pool is
		#   looked up in their standees
		var units: Array[StringName] = [artist_id]
		units.append_array(_catalog.artist(artist_id).summon_pool.keys())
		for unit_id: StringName in units:
			var art: StandeeArt = standees.get(unit_id, null)
			if art == null or art.front == null or art.back == null:
				missing.append(String(unit_id))
		# And no standee is listed for a unit the Artist doesn't have
		for listed: StringName in standees:
			assert_true(units.has(listed), "%s lists a standee for %s, which it doesn't have." % [artist_id, listed])
	# Then each has a front and a back texture
	assert_eq(missing, [] as Array[String], "Every unit should have standee art, front and back.")


# Requirement: each unit stands as its own standee, in its owner's colour.
func test_each_unit_stands_as_its_own_standee() -> void:
	# Given the standee factory over the real visuals
	# When it makes the Calligrapher's Artist and her blue Sealbrush Spirit
	var artist: StandeePresentation = _new_standee(&"calligrapher", &"calligrapher")
	var spirit: StandeePresentation = _new_standee(&"calligrapher.sealbrush_spirit_blue", &"calligrapher")
	# Then each shows its own front art
	var standees: Dictionary[StringName, StandeeArt] = _visuals.artist_visuals(&"calligrapher").standees
	assert_eq(artist.front_art(), standees[&"calligrapher"].front, "The Artist should show her own art.")
	assert_eq(spirit.front_art(), standees[&"calligrapher.sealbrush_spirit_blue"].front, "The Spirit should show its own art.")
	# And the two show different art
	assert_ne(artist.front_art(), spirit.front_art(), "Different units should look different.")


# Requirement: a jump hops and a teleport blinks; a plain move slides.
func test_jumps_hop_teleports_blink_and_moves_slide() -> void:
	# Given the engine's move events: a one-zone move, a jump into the very
	#   next empty zone, and a teleport (each carries "jumped" or "teleported"
	#   only when it is one), shown to the test table one at a time
	var table: TableSceneForTests = TableSceneForTests.new()
	add_child_autofree(table)
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	var view: GameView = game.first_view()
	table.presenter.show_view(view)
	var artist_unit: int = -1
	for unit_id: int in view.visible_state["units"]:
		if view.visible_state["units"][unit_id]["owner_player"] == 0:
			artist_unit = unit_id
	var start: Vector2i = view.visible_state["units"][artist_unit]["zone"]
	var highest_points: Array[float] = []
	var smallest_sizes: Array[float] = []
	for details: Dictionary in [{}, {"jumped": true}, {"teleported": true}]:
		var move: GameEvent = GameEvent.new()
		move.kind = GameEvent.Kind.UNIT_MOVED
		move.public_details = {"unit_id": artist_unit, "from": start, "to": start + Vector2i(0, 1), "skipped_zones": []}
		move.public_details.merge(details)
		move.private_viewer = GameEvent.NO_PRIVATE_VIEWER
		table.presenter.show_view(view)
		# When each is presented, and the standee's height and size watched
		#   frame by frame
		table.presenter.present([move], view)
		var standee: StandeePresentation = table.characters_by_zone()[start] as StandeePresentation
		var highest: float = 0.0
		var smallest: float = 1.0
		for frame: int in range(60):
			table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
			if is_instance_valid(standee):
				highest = max(highest, standee.position.y)
				smallest = min(smallest, (standee.get_child(0) as Node3D).scale.x)
		highest_points.append(highest)
		smallest_sizes.append(smallest)
	# Then the move slides along the table, the jump hops (even with no zone
	#   skipped) and the teleport blinks out and back
	assert_almost_eq(highest_points[0], 0.0, 0.001, "A plain move should slide along the table.")
	assert_gt(highest_points[1], 0.3, "A jump should hop, even into the very next zone.")
	assert_lt(smallest_sizes[2], 0.2, "A teleport should blink out and back.")
	assert_almost_eq(smallest_sizes[1], 1.0, 0.001, "A jump shouldn't blink.")


# Requirement: an exhausted unit is greyed out; a refreshed one gets its
# colours back (the user, 2026-12-06: "grey them out instead"). It doesn't
# lean or turn.
func test_an_exhausted_unit_greys_out_and_a_refreshed_one_regains_its_colours() -> void:
	# Given a standee in the tree
	var standee: StandeePresentation = _new_standee(&"dancer", &"dancer")
	var body: Node3D = standee.get_child(0) as Node3D
	var upright: Basis = body.basis
	# When it is shown exhausted, then refreshed
	var grey_time: int = standee.show_exhausted(true)
	standee.advance(grey_time)
	var exhausted_greyness: float = standee.greyness_shown()
	var exhausted_basis: Basis = body.basis
	var colour_time: int = standee.show_exhausted(false)
	standee.advance(colour_time)
	# Then it turns fully grey, then back to its own colours
	assert_almost_eq(exhausted_greyness, 1.0, 0.001, "An exhausted standee should be grey.")
	assert_almost_eq(standee.greyness_shown(), 0.0, 0.001, "A refreshed standee should show its own colours.")
	# And it neither leans nor turns
	assert_true(exhausted_basis.is_equal_approx(upright), "An exhausted standee shouldn't lean or turn.")
	# And showing it refreshed again takes no time
	assert_eq(standee.show_exhausted(false), 0, "Refreshing a standing unit should take no time.")


# Requirement: a removed unit vanishes and leaves the board.
func test_a_removed_unit_vanishes_and_leaves_the_board() -> void:
	# Given the test table in a scripted match where a Summon is removed
	var table: TableSceneForTests = TableSceneForTests.new()
	add_child_autofree(table)
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	table.presenter.show_view(game.first_view())
	var removed_zone: Vector2i = Vector2i(-1, -1)
	var events: Array[GameEvent] = []
	while removed_zone.x < 0 and game.answer_once():
		events = game.take_events()
		for event: GameEvent in events:
			if event.kind == GameEvent.Kind.UNIT_REMOVED:
				removed_zone = event.public_details["zone"]
		if removed_zone.x < 0:
			table.presenter.show_view(game.view())
	assert_gt(removed_zone.x, -1, "The scripted match should remove a Summon.")
	# When those events are presented until idle
	table.presenter.present(events, game.view())
	var frames: int = 0
	while not table.presenter.is_idle() and frames < ScriptedTableMatch.MOST_FRAMES_PER_ANSWER:
		table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
		frames += 1
	# Then exactly the view's units stand on the board: none in the Summon's
	#   old zone unless the view put another unit there, and both Artists
	var units: Dictionary = game.view().visible_state["units"]
	var standing: Dictionary[Vector2i, CharacterPresentation] = table.characters_by_zone()
	var zones_in_view: Array[Vector2i] = []
	for unit_id: int in units:
		zones_in_view.append(units[unit_id]["zone"])
	assert_eq(standing.size(), units.size(), "Only the view's units should stand on the board.")
	assert_eq(standing.has(removed_zone), zones_in_view.has(removed_zone), "The removed Summon should be gone from its zone.")


# Requirement: the presenter reaches characters and effects only through
# their interfaces; game code never names a concrete presentation, effect
# scene or model (vetting rule V24).
func test_presentations_are_reached_only_through_their_interfaces() -> void:
	# Given every script under table/ except the composition root and the
	#   classes that are those presentations or their factories
	var scanned: Array[String] = []
	for path: String in _scanner.scripts_under(TABLE_SCRIPTS_FOLDER, []):
		if not ALLOWED_TO_NAME_PRESENTATIONS.has(path):
			scanned.append(path)
	assert_true(scanned.has("res://table/presentation/animated_match_presenter.gd"), "The scan should reach the presenter.")
	# When each is searched (comments left out, quoted text kept) for
	#   StandeePresentation, SceneVisualEffectPlayer, AnimatedModelPresentation
	#   or a ".tscn" path
	var names: RegEx = RegEx.create_from_string(PRESENTATION_NAMES)
	var findings: Array[String] = []
	for path: String in scanned:
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		for line_index: int in range(lines.size()):
			var found: RegExMatch = names.search(_scanner.code_and_strings(lines[line_index]))
			if found != null:
				findings.append("%s:%d mentions %s" % [path, line_index + 1, found.get_string()])
	# Then nothing is found, and each finding names the file and line
	assert_eq(findings, [] as Array[String], "Only the composition root and the presentations themselves may name a concrete presentation or scene.")
