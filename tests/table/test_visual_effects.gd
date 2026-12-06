extends GutTest

## Requirements for the visual effects (step 4.4; "Full effects this
## campaign").

const GOLDEN_SEEDS: Array[int] = [20261295, 20261311, 20261348]

var _catalog: CardCatalog = ResourceCardCatalog.new(TableSceneForTests.ARTISTS)


func _new_table() -> TableSceneForTests:
	# Plain-English implementation:
	# 1. Add the real test table to the tree (freed after the test) and
	#    return it.
	var table: TableSceneForTests = TableSceneForTests.new()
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
	# When each card effect and each general effect is played at a zone
	var durations: Dictionary[String, int] = {}
	for card_id: StringName in _catalog.card_ids():
		for effect_index: int in range(_catalog.card(card_id).effects.size()):
			durations["%s/%d" % [card_id, effect_index]] = table.effects.play_card_effect(card_id, effect_index, Vector3.ZERO, 0)
	for kind: GeneralVisualEffect.Kind in GeneralVisualEffect.Kind.values():
		durations[GeneralVisualEffect.Kind.keys()[kind]] = table.effects.play_general_effect(kind, Vector3.ZERO)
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
