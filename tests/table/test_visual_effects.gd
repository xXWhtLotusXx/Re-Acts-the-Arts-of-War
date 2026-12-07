extends GutTest

## Requirements for the visual effects (step 4.4; "Full effects this
## campaign").

const GOLDEN_SEEDS: Array[int] = [20261295, 20261311, 20261348]

var _catalog: CardCatalog = ResourceCardCatalog.new(TableSceneForTests.ARTISTS)


func _new_table(awakening: TableSceneForTests.Awakening = TableSceneForTests.Awakening.VIDEO) -> TableSceneForTests:
	# Plain-English implementation:
	# 1. Add the real test table, with the Ascension presentation chosen, to
	#    the tree (freed after the test) and return it.
	var table: TableSceneForTests = TableSceneForTests.new(awakening)
	add_child_autofree(table)
	return table


# Requirement: every card effect of every implemented Artist has its own
# visual effect (vetting rule V24).
func test_every_card_effect_has_its_own_visual_effect() -> void:
	# Given the card catalog and the visuals for the Calligrapher and the Dancer
	var table: TableSceneForTests = _new_table()
	# When every effect box of every card of theirs is looked up in the effect
	#   player
	var missing: Array[String] = []
	var checked: int = 0
	for card_id: StringName in _catalog.card_ids():
		for effect_index: int in range(_catalog.card(card_id).effects.size()):
			checked += 1
			if not table.effects.has_card_effect(card_id, effect_index):
				missing.append("%s/%d" % [card_id, effect_index])
	# Then each has a visual effect, and the missing ones are listed by name
	assert_gt(checked, 20, "Both Artists' card effects should have been checked.")
	assert_eq(missing, [] as Array[String], "Every card effect should have its own visual effect.")
	# And an effect box that doesn't exist (index 9 of a card) has none
	assert_false(table.effects.has_card_effect(&"calligrapher.flowing_ink", 9), "A card effect that doesn't exist should have no visual.")


# Requirement: every effect scene, card or general, plays and finishes.
func test_every_effect_scene_plays_and_finishes() -> void:
	# Given the effect player in the tree
	var table: TableSceneForTests = _new_table()
	# When each card effect, and each general effect in each Artist's
	#   palette, is played at a zone
	var durations: Dictionary[String, int] = {}
	for card_id: StringName in _catalog.card_ids():
		for effect_index: int in range(_catalog.card(card_id).effects.size()):
			durations["%s/%d" % [card_id, effect_index]] = table.effects.play_card_effect(card_id, effect_index, Vector3.ZERO)
	for artist_id: StringName in TableSceneForTests.ARTISTS:
		var palette: EffectPalette = table.visuals.artist_visuals(artist_id).effect_palette
		for kind: GeneralVisualEffect.Kind in GeneralVisualEffect.Kind.values():
			durations["%s@%s" % [GeneralVisualEffect.Kind.keys()[kind], artist_id]] = table.effects.play_general_effect(kind, Vector3.ZERO, palette)
	# Then each reports a duration above zero
	for effect_name: String in durations:
		assert_gt(durations[effect_name], 0, "%s should take some time." % effect_name)
	assert_eq(table.effects.effects_playing(), durations.size(), "Every effect should be playing.")
	# And once the longest has passed, no effect is left playing
	var longest: int = durations.values().max()
	for frame: int in range(ceili(float(longest) / ScriptedTableMatch.FRAME_MILLISECONDS) + 1):
		table.effects.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
	assert_eq(table.effects.effects_playing(), 0, "Every effect should finish and be freed.")


# Requirement: a resolved card plays its own effect where it lands, before the
# moves and hits it causes.
func test_a_resolved_card_plays_its_own_effect() -> void:
	# Given the test table in a scripted match
	var table: TableSceneForTests = _new_table()
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	table.presenter.show_view(game.first_view())
	# When the events up to the first CHAIN_SLOT_RESOLVING are presented
	var resolving: GameEvent = null
	var events: Array[GameEvent] = []
	while resolving == null and game.answer_once():
		events = game.take_events()
		for event: GameEvent in events:
			if resolving == null and event.kind == GameEvent.Kind.CHAIN_SLOT_RESOLVING:
				resolving = event
		if resolving == null:
			table.presenter.show_view(game.view())
	assert_not_null(resolving, "The scripted match should resolve a chain slot.")
	var before: Array[String] = table.effects.effects_started()
	var resolving_index: int = events.find(resolving)
	table.presenter.present(events.slice(0, resolving_index + 1), game.view())
	var frames: int = 0
	while not table.presenter.is_idle() and frames < ScriptedTableMatch.MOST_FRAMES_PER_ANSWER:
		table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
		frames += 1
	# Then that slot's card effect ("card_id/effect_index") is the effect
	#   started for it
	var started: Array[String] = table.effects.effects_started().slice(before.size())
	var expected: String = "%s/%d" % [resolving.public_details["card_id"], resolving.public_details["effect_index"]]
	assert_eq(started, [expected] as Array[String], "Only that card's own effect should start for its slot.")
	# And the engine reported it before any of the events the effect caused
	var first_effect_event: int = events.find_custom(func(event: GameEvent) -> bool: return event.kind in [GameEvent.Kind.UNIT_MOVED, GameEvent.Kind.ARTIST_DAMAGED, GameEvent.Kind.TOKENS_ADDED, GameEvent.Kind.UNIT_SUMMONED])
	if first_effect_event >= 0:
		assert_lt(resolving_index, first_effect_event, "The card's effect should show before what it causes.")


# Requirement: a Block shattering and an Artist Descending show their effects,
# even though the golden games may not reach them.
func test_a_block_and_a_descent_show_their_effects() -> void:
	# Given the test table showing a match's first view
	var table: TableSceneForTests = _new_table()
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	table.presenter.show_view(game.first_view())
	# When a HIT_PREVENTED and an ARTIST_DESCENDED, as the engine reports them,
	#   are presented
	var blocked: GameEvent = GameEvent.new()
	blocked.kind = GameEvent.Kind.HIT_PREVENTED
	blocked.public_details = {"zone": Vector2i(2, 3)}
	blocked.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	var descended: GameEvent = GameEvent.new()
	descended.kind = GameEvent.Kind.ARTIST_DESCENDED
	descended.public_details = {"player": 0}
	descended.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	table.presenter.present([blocked, descended], game.first_view())
	var frames: int = 0
	while not table.presenter.is_idle() and frames < ScriptedTableMatch.MOST_FRAMES_PER_ANSWER:
		table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
		frames += 1
	# Then the Block shatters and the Artist's Descent shows, in that order
	assert_eq(table.effects.effects_started(), ["BLOCK_SHATTER", "DESCEND"] as Array[String], "A Block and a Descent should each show their effect.")


# Requirement: hits, Blocks, summons, removals, Masterpieces, Ascension and
# Descent show their general effects.
func test_general_events_show_their_general_effects() -> void:
	# Given the test table and the three golden seeds' scripted matches, each
	#   played to its end
	var expected_effects: Dictionary[GameEvent.Kind, Array] = {
		GameEvent.Kind.ARTIST_DAMAGED: ["DAMAGE_HIT"],
		GameEvent.Kind.HIT_PREVENTED: ["BLOCK_SHATTER"],
		GameEvent.Kind.HIT_ON_EMPTY_ZONE: ["HIT_ON_EMPTY_ZONE"],
		GameEvent.Kind.UNIT_SUMMONED: ["SUMMON_APPEAR"],
		GameEvent.Kind.UNIT_REMOVED: ["SUMMON_VANISH"],
		GameEvent.Kind.ARTIST_ASCENDED: ["MASTERPIECE_COMPLETED", "ASCEND"],
		GameEvent.Kind.ARTIST_DESCENDED: ["DESCEND"],
	}
	var kinds_seen: Dictionary[GameEvent.Kind, int] = {}
	for random_seed: int in GOLDEN_SEEDS:
		var table: TableSceneForTests = _new_table()
		var game: ScriptedTableMatch = ScriptedTableMatch.new(random_seed)
		table.presenter.show_view(game.first_view())
		var expected_order: Array[String] = []
		while game.answer_once():
			var events: Array[GameEvent] = game.take_events()
			for event: GameEvent in events:
				if expected_effects.has(event.kind):
					kinds_seen[event.kind] = kinds_seen.get(event.kind, 0) + 1
					for effect_name: String in expected_effects[event.kind]:
						expected_order.append(effect_name)
			table.presenter.present(events, game.view())
			var frames: int = 0
			while not table.presenter.is_idle() and frames < ScriptedTableMatch.MOST_FRAMES_PER_ANSWER:
				table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
				frames += 1
		# When the events presented are compared with the general effects
		#   started
		_wait_until_idle(table)
		var general_started: Array[String] = table.effects.effects_started().filter(func(effect_name: String) -> bool: return not effect_name.contains("/"))
		# Then each such event started its effects, in the same order
		assert_eq(general_started, expected_order, "Seed %d: each event should start its general effects, in order." % random_seed)
		table.queue_free()
	# And across the three matches each of those event kinds happened at least
	#   once, so no check passes for want of an example (a Descent and a Block
	#   need the Calligrapher's detonation and a Block token, which these games
	#   may not reach; those are reported rather than failed)
	for kind: GameEvent.Kind in [GameEvent.Kind.ARTIST_DAMAGED, GameEvent.Kind.HIT_ON_EMPTY_ZONE, GameEvent.Kind.UNIT_SUMMONED, GameEvent.Kind.UNIT_REMOVED, GameEvent.Kind.ARTIST_ASCENDED]:
		assert_gt(kinds_seen.get(kind, 0), 0, "The golden games should include %s." % GameEvent.Kind.keys()[kind])
	for kind: GameEvent.Kind in [GameEvent.Kind.HIT_PREVENTED, GameEvent.Kind.ARTIST_DESCENDED]:
		if kinds_seen.get(kind, 0) == 0:
			gut.p("Not reached by the golden games: %s (covered by the scene test above)." % GameEvent.Kind.keys()[kind])


func _wait_until_idle(table: TableSceneForTests) -> void:
	# Plain-English implementation:
	# 1. Advance the presenter a frame at a time until it is idle, at most
	#    MOST_FRAMES_PER_ANSWER frames.
	var frames: int = 0
	while not table.presenter.is_idle() and frames < ScriptedTableMatch.MOST_FRAMES_PER_ANSWER:
		table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
		frames += 1


func _palette(table: TableSceneForTests, artist_id: StringName) -> EffectPalette:
	# Plain-English implementation:
	# 1. The Artist's effect palette from the table's visuals.
	return table.visuals.artist_visuals(artist_id).effect_palette


func _new_effect(table: TableSceneForTests, path: String, artist_id: StringName, variation_seed: int) -> LayeredVisualEffect:
	# Plain-English implementation:
	# 1. Instance the effect scene under the table and start it in the
	#    Artist's palette with the variation seed.
	var effect: LayeredVisualEffect = (load(path) as PackedScene).instantiate() as LayeredVisualEffect
	table.add_child(effect)
	effect.start(_palette(table, artist_id), variation_seed)
	return effect


## Everything an effect shows now, as text: every mesh's transform and
## visibility, every swarm piece's transform, every ribbon's span and every
## koi's place, and the shader settings that change.
func _snapshot(root: LayeredVisualEffect) -> String:
	# Plain-English implementation:
	# 1. Walk the tree; for a ribbon write its shown span and a point of its
	#    path, for a swarm where each piece is, for a koi where its nose is,
	#    at the effect's time; for each hidden mesh just that it is hidden;
	#    for each shown mesh instance its path and transform; for a MultiMesh,
	#    every instance's transform and data; for an ImmediateMesh, its
	#    surface count; for a shader material, its changing settings.
	var moment: int = root.elapsed_milliseconds()
	var lines: PackedStringArray = PackedStringArray()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children())
		var ribbon: RibbonLayer = node as RibbonLayer
		if ribbon != null:
			lines.append("%s span %s through %s" % [root.get_path_to(node), ribbon.revealed_span_at(moment), ribbon.path_point(0.3)])
		var swarm: SwarmLayer = node as SwarmLayer
		if swarm != null:
			for index: int in range(swarm.piece_count):
				lines.append("%s piece %d at %s" % [root.get_path_to(node), index, swarm.piece_position_at(index, moment)])
		var koi: KoiLayer = node as KoiLayer
		if koi != null:
			lines.append("%s nose %s" % [root.get_path_to(node), koi.nose_distance_at(moment)])
		var visual: GeometryInstance3D = node as GeometryInstance3D
		if visual == null:
			continue
		# Meshes made at run time get generated names, so name them by their
		# layer and place instead.
		# A hidden mesh shows nothing, whatever it last held.
		if not visual.visible:
			lines.append("%s#%d hidden" % [root.get_path_to(node.get_parent()), node.get_index()])
			continue
		lines.append("%s#%d %s" % [root.get_path_to(node.get_parent()), node.get_index(), visual.transform])
		var material: ShaderMaterial = visual.material_override as ShaderMaterial
		if material != null:
			for setting: String in ["erosion", "opacity", "boil_frame", "flow_offset"]:
				lines.append("  %s=%s" % [setting, material.get_shader_parameter(setting)])
		var multimesh_instance: MultiMeshInstance3D = node as MultiMeshInstance3D
		if multimesh_instance != null:
			for index: int in range(multimesh_instance.multimesh.instance_count):
				lines.append("  %s %s" % [multimesh_instance.multimesh.get_instance_transform(index), multimesh_instance.multimesh.get_instance_custom_data(index)])
		var mesh_instance: MeshInstance3D = node as MeshInstance3D
		if mesh_instance != null and mesh_instance.mesh is ImmediateMesh:
			lines.append("  %d surfaces" % mesh_instance.mesh.get_surface_count())
	return "\n".join(lines)


# Requirement: a swarm piece's place is a closed-form function of its age:
# start + velocity·t + ½·gravity·t², and a falling piece lands when that
# reaches the table.
func test_a_swarm_piece_is_where_its_closed_form_puts_it() -> void:
	# Given a piece thrown from 0.5 up at (1, 2, 0) under gravity 10
	var piece: SwarmPiece = SwarmPiece.new()
	piece.start_position = Vector3(0.0, 0.5, 0.0)
	piece.velocity = Vector3(1.0, 2.0, 0.0)
	piece.acceleration = Vector3(0.0, -10.0, 0.0)
	# When it is asked where it is 0.3 s after its birth, and when it lands
	var position: Vector3 = piece.position_at(0.3)
	var landing: float = piece.landing_seconds()
	# Then it is at (0.3, 0.5 + 0.6 - 0.45, 0) and lands when its height is 0
	assert_almost_eq(position.x, 0.3, 0.0001, "It should have travelled velocity × time sideways.")
	assert_almost_eq(position.y, 0.65, 0.0001, "Its height should be start + velocity·t − ½·g·t².")
	assert_almost_eq(piece.position_at(landing).y, 0.0, 0.0001, "It should land exactly on the table.")
	assert_gt(landing, 0.3, "It should still be in the air at 0.3 s.")
	# And a piece floating upwards never lands
	var floating: SwarmPiece = SwarmPiece.new()
	floating.start_position = Vector3(0.0, 0.2, 0.0)
	floating.velocity = Vector3.UP
	floating.acceleration = Vector3.UP
	assert_eq(floating.landing_seconds(), -1.0, "A piece floating up should never land.")


# Requirement: a swarm made from the same seeds is the same swarm, and a
# different play's seed throws its pieces differently (repeatable, yet
# hand-made each time).
func test_a_swarm_is_repeatable_for_a_seed_and_differs_between_plays() -> void:
	# Given the ink splat's drops in the Calligrapher's palette
	var table: TableSceneForTests = _new_table()
	var palette: EffectPalette = _palette(table, &"calligrapher")
	var recipe: Node = (load("res://table/effects/recipes/ink_splat.tscn") as PackedScene).instantiate()
	table.add_child(recipe)
	var swarm: SwarmLayer = recipe.get_node("Drops") as SwarmLayer
	# When its pieces are made twice with one seed, and once with another
	var first: Array[SwarmPiece] = swarm.make_pieces(palette, 5)
	var again: Array[SwarmPiece] = swarm.make_pieces(palette, 5)
	var other: Array[SwarmPiece] = swarm.make_pieces(palette, 6)
	# Then the same seed gives the same pieces, and another seed different ones
	assert_eq(first[3].velocity, again[3].velocity, "The same seeds should make the same pieces.")
	assert_ne(first[3].velocity, other[3].velocity, "Another play's seed should throw the pieces differently.")


# Requirement: a brush stroke is painted by a moving brush head: the span of
# its path that shows grows with its head curve, starting from nothing.
func test_a_stroke_is_revealed_along_its_path_over_time() -> void:
	# Given the shared brush stroke
	var table: TableSceneForTests = _new_table()
	var recipe: Node = (load("res://table/effects/recipes/brush_stroke.tscn") as PackedScene).instantiate()
	table.add_child(recipe)
	var stroke: RibbonLayer = recipe.get_node("Stroke") as RibbonLayer
	# When its revealed span is asked before it starts, early, at the impact
	#   and once painted
	var at_start: Vector2 = stroke.revealed_span_at(0)
	var early: Vector2 = stroke.revealed_span_at(40)
	var at_impact: Vector2 = stroke.revealed_span_at(90)
	var painted: Vector2 = stroke.revealed_span_at(400)
	# Then it grows from nothing, past halfway at the impact, to the whole
	#   path, always from its start (the tail stays where the brush landed)
	assert_eq(at_start.y, 0.0, "Nothing should be painted at the very start.")
	assert_true(early.y > 0.0 and early.y < at_impact.y, "The brush should be partway along early on.")
	assert_gt(at_impact.y, 0.5, "The stroke should be past halfway at the impact flash.")
	assert_almost_eq(painted.y, 1.0, 0.001, "The whole stroke should be painted once the brush has passed.")
	assert_eq(painted.x, 0.0, "A brush stroke stays from where the brush landed.")
	assert_eq(stroke.revealed_span_at(stroke.end_milliseconds()), Vector2.ZERO, "Nothing should show once the stroke has ended.")


# Requirement: everything moves on the effect's own clock, so the same effect
# advanced the same way twice shows the same thing, and even different steps
# to the same moment show the same thing.
func test_the_same_effect_stepped_the_same_way_shows_the_same_state() -> void:
	# Given two plays of the Calligrapher's strike and of a Dancing Fish with
	#   one variation seed each
	var table: TableSceneForTests = _new_table()
	for setup: Array in [["res://data/artists/calligrapher/visuals/effects/sealbrush_spirit_strike.tscn", &"calligrapher"], ["res://data/artists/dancer/visuals/effects/dancing_fish_golden.tscn", &"dancer"]]:
		var first: LayeredVisualEffect = _new_effect(table, setup[0], setup[1], 42)
		var second: LayeredVisualEffect = _new_effect(table, setup[0], setup[1], 42)
		var uneven: LayeredVisualEffect = _new_effect(table, setup[0], setup[1], 42)
		# When the first two advance by the same frames, and the third by
		#   uneven steps to the same moment
		for frame: int in range(20):
			first.advance(16)
			second.advance(16)
		for step: int in [5, 40, 1, 100, 174]:
			uneven.advance(step)
		# Then all three show exactly the same thing
		var shown: String = _snapshot(first)
		assert_gt(shown.length(), 100, "The effect should show something to compare.")
		assert_eq(_snapshot(second), shown, "%s stepped the same way twice should show the same state." % setup[0])
		assert_eq(_snapshot(uneven), shown, "%s should look the same at a moment however its clock was stepped." % setup[0])
		for effect: Node in [first, second, uneven]:
			effect.free()


# Requirement: each play of a brush stroke is hand-made differently (its path,
# pressure and ink differ from the variation seed), yet the same seed paints
# the same stroke.
func test_each_play_of_a_stroke_is_hand_made_differently() -> void:
	# Given the Calligrapher's strike played with three variation seeds, two
	#   of them equal
	var table: TableSceneForTests = _new_table()
	var path: String = "res://data/artists/calligrapher/visuals/effects/sealbrush_spirit_strike.tscn"
	var plays: Array[LayeredVisualEffect] = [_new_effect(table, path, &"calligrapher", 1), _new_effect(table, path, &"calligrapher", 1), _new_effect(table, path, &"calligrapher", 2)]
	# When the middle of each one's stroke is found
	var middles: Array[Vector3] = []
	for play: LayeredVisualEffect in plays:
		var stroke: RibbonLayer = play.get_node("Slash/Stroke") as RibbonLayer
		middles.append(stroke.path_point(0.5))
	# Then equal seeds paint the same path and another seed a different one
	assert_eq(middles[0], middles[1], "The same variation seed should paint the same stroke.")
	assert_gt(middles[0].distance_to(middles[2]), 0.01, "Another play should paint a visibly different stroke.")
	for play: LayeredVisualEffect in plays:
		play.free()


# Requirement: the Ascension sequence keeps the shared beat table: the wipe
# covers the screen by 0.3 s, the signature is fully formed at 1.2 s, the
# character lands at 2.0 s, the eyes ignite at 2.2 s, the banner lands at
# 2.6 s, the white-gold flash is full at 4.75 s and the table is back by 5.0 s.
func test_the_ascension_beats_land_at_their_times() -> void:
	# Given the Ascension sequence playing for the Dancer
	var table: TableSceneForTests = _new_table(TableSceneForTests.Awakening.CODE_BUILT)
	var length: int = table.ascension.play(table.visuals.artist_visuals(&"dancer"))
	# When it is stepped to each beat's edges
	var at: Dictionary[int, Dictionary] = {}
	var elapsed: int = 0
	for moment: int in [100, 299, 300, 1199, 1200, 1999, 2000, 2199, 2200, 2599, 2600, 4600, 4750, 4999]:
		table.ascension.advance(moment - elapsed)
		elapsed = moment
		at[moment] = {
			"coverage": table.ascension.world_coverage(),
			"formed": table.ascension.signature_formed(),
			"entry": table.ascension.character_entry(),
			"eyes": table.ascension.eyes_lit(),
			"banner": table.ascension.banner_landed(),
			"flash": table.ascension.flash_strength(),
		}
	table.ascension.advance(5000 - elapsed)
	# Then each beat lands on its time, and not before
	assert_eq(length, 5000, "The sequence should take 5 seconds until the table shows again.")
	assert_true(at[100]["coverage"] > 0.0 and at[100]["coverage"] < 1.0, "The wipe should be partway at 0.1 s.")
	assert_eq(at[300]["coverage"], 1.0, "The world should cover the whole screen from 0.3 s.")
	assert_lt(at[1199]["formed"], 1.0, "The signature should still be forming just before 1.2 s.")
	assert_eq(at[1200]["formed"], 1.0, "The signature should be fully formed at 1.2 s.")
	assert_lt(at[1999]["entry"], 1.0, "The character should still be entering just before 2.0 s.")
	assert_eq(at[2000]["entry"], 1.0, "The character should land at 2.0 s.")
	assert_false(at[2199]["eyes"], "The eyes should not be lit before 2.2 s.")
	assert_true(at[2200]["eyes"], "The eyes should ignite at 2.2 s.")
	assert_false(at[2599]["banner"], "The banner should not have landed before 2.6 s.")
	assert_true(at[2600]["banner"], "The banner should land at 2.6 s.")
	assert_eq(at[4600]["flash"], 0.0, "The white-gold flash should start at 4.6 s.")
	assert_eq(at[4750]["flash"], 1.0, "The white-gold flash should be full at 4.75 s.")
	assert_lt(at[4999]["flash"], 0.1, "The flash should have nearly faded as the table returns.")
	assert_false(table.ascension.is_playing(), "The sequence should be over at 5.0 s.")
	assert_false(table.ascension.visible, "The sequence should hide itself when it is over.")


# Requirement: the awakening is its own scene: from the end of the wipe until
# the flash is full, the Artist's world covers the whole screen, above the
# table's own overlay, so the table is never seen behind it.
func test_the_ascension_never_shows_the_table() -> void:
	# Given the Ascension sequence playing for the Calligrapher
	var table: TableSceneForTests = _new_table(TableSceneForTests.Awakening.CODE_BUILT)
	table.ascension.play(table.visuals.artist_visuals(&"calligrapher"))
	# When it is stepped frame by frame from 0.3 s to the full flash
	table.ascension.advance(300)
	var uncovered_frames: Array[int] = []
	var elapsed: int = 300
	while elapsed < ArtistAwakeningSequence.FLASH_FULL_MILLISECONDS:
		if table.ascension.world_coverage() < 1.0:
			uncovered_frames.append(elapsed)
		table.ascension.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
		elapsed += ScriptedTableMatch.FRAME_MILLISECONDS
	# Then the world covers the whole screen on every frame, drawn above the
	#   table's overlay layer
	assert_eq(uncovered_frames, [] as Array[int], "The Artist's world should cover the whole screen until the flash is full.")
	assert_gt(table.ascension.layer, 1, "The awakening should be drawn above the table and its overlay.")
	assert_true(table.ascension.visible, "The awakening should still be showing under the flash.")


# Requirement: an Artist Ascending shows the Masterpiece effect, then their
# awakening fills the screen, and only once it has returned to the table does
# the Ascend effect play on their standee (the beat table's last beat).
func test_ascending_plays_the_awakening_before_the_ascend_effect() -> void:
	# Given the test table showing a match's first view, with player 0's
	#   Artist on the board
	var table: TableSceneForTests = _new_table(TableSceneForTests.Awakening.CODE_BUILT)
	var game: ScriptedTableMatch = ScriptedTableMatch.new()
	table.presenter.show_view(game.first_view())
	# When an ARTIST_ASCENDED for player 0, as the engine reports it, is
	#   presented and the table advanced until the awakening starts
	var ascended: GameEvent = GameEvent.new()
	ascended.kind = GameEvent.Kind.ARTIST_ASCENDED
	ascended.public_details = {"player": 0, "completed_slots": [0, 1, 2]}
	ascended.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	table.presenter.present([ascended], null)
	var frames: int = 0
	while not table.ascension.is_playing() and frames < 500:
		table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
		frames += 1
	var started_during_awakening: Array[String] = table.effects.effects_started()
	_wait_until_idle(table)
	# Then the Masterpiece effect came first, the awakening played, and the
	#   Ascend effect started only after it
	assert_true(frames < 500, "The awakening should start after the Masterpiece effect.")
	assert_eq(started_during_awakening, ["MASTERPIECE_COMPLETED"] as Array[String], "Only the Masterpiece effect should have played before the awakening.")
	assert_eq(table.effects.effects_started(), ["MASTERPIECE_COMPLETED", "ASCEND"] as Array[String], "The Ascend effect should play once the awakening is over.")
	assert_false(table.ascension.is_playing(), "The awakening should be over when the table is idle.")
