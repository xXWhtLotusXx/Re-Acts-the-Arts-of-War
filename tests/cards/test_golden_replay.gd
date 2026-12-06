extends GutTest

## The golden replays (step 2.5): the scripted Calligrapher versus Dancer games,
## with the real cards, must play exactly as recorded. Recording them again is
## a deliberate act (tools/golden_replay/README.md).

var _game: ScriptedCardGame = ScriptedCardGame.new()


# Requirement: each scripted Calligrapher versus Dancer game plays exactly as
# its committed golden file records it: the same setup, the same answers, the
# same outcome, the same effects played, the same readable log and the same
# fingerprint at every step.
func test_the_scripted_games_match_their_golden_files() -> void:
	for random_seed: int in ScriptedCardGame.GOLDEN_SEEDS:
		_assert_matches_its_golden_file(random_seed)


func _assert_matches_its_golden_file(random_seed: int) -> void:
	# Plain-English implementation:
	# 1. Load the seed's golden file, asserting it exists.
	# 2. Play the game with that seed again.
	# 3. Assert the setup, the log, the effects played, the answer count, no
	#    rejections, the outcome and the steps' hash all match.
	# Given the committed golden file
	var golden: GoldenReplay = _golden_for(random_seed)
	if golden == null:
		return
	# When the scripted game is played again
	var replayed: GoldenReplay = _game.play(random_seed)
	# Then its setup matches
	assert_eq(replayed.player_one_artist_id, golden.player_one_artist_id, "Player 1's Artist should match.")
	assert_eq(replayed.player_two_artist_id, golden.player_two_artist_id, "Player 2's Artist should match.")
	assert_eq(replayed.random_seed, golden.random_seed, "The seed should match.")
	assert_eq(replayed.first_player_selection, golden.first_player_selection, "The first-player setting should match.")
	# And the game went the same way: log first, so a difference reads clearly
	assert_eq(replayed.command_log, golden.command_log, "Every answer, question and option should match the recorded log.")
	assert_eq(replayed.effects_played, golden.effects_played, "The same effect boxes should be played.")
	assert_eq(replayed.answers_given, golden.answers_given, "The game should take the same number of answers.")
	assert_eq(replayed.rejected_answers, 0, "No scripted answer should be rejected.")
	assert_eq(replayed.outcome, golden.outcome, "The game should end the same way.")
	assert_eq(replayed.steps_sha256, golden.steps_sha256,
			"Every step's state, events and question should match. (If only this differs while the log matches, something not shown in the log changed, which may be how Godot encodes the saved state; see tools/golden_replay/README.md.)")


# Requirement: each golden game is a real game: it finishes, and both Artists
# play their own cards in it (a golden file of an empty game would guard
# nothing).
func test_the_golden_games_are_real_games() -> void:
	for random_seed: int in ScriptedCardGame.GOLDEN_SEEDS:
		# Given the committed golden file
		var golden: GoldenReplay = _golden_for(random_seed)
		if golden == null:
			continue
		# Then the game ended before the answer limit
		assert_ne(golden.outcome, GameState.Outcome.IN_PROGRESS, "Seed %d's game should finish." % random_seed)
		assert_lt(golden.answers_given, ScriptedCardGame.MAXIMUM_ANSWERS, "Seed %d's game should end before the answer limit." % random_seed)
		# And both Artists played cards of their own
		assert_true(golden.command_log.contains("-> calligrapher."), "The Calligrapher should play her cards.")
		assert_true(golden.command_log.contains("-> dancer."), "The Dancer should play his cards.")


# Requirement: the golden games guard every card: each effect box of both
# Artists' cards that can be played (deck cards, Ability cards, Summons, and the
# Calligrapher's Ascended side) is played at least once in them, so changing
# any card's behaviour changes a recorded game.
func test_the_golden_games_play_every_card() -> void:
	# Given the committed golden files and both Artists' real cards
	var effects_played: Array[String] = []
	for random_seed: int in ScriptedCardGame.GOLDEN_SEEDS:
		var golden: GoldenReplay = _golden_for(random_seed)
		if golden != null:
			effects_played.append_array(golden.effects_played)
	var catalog: ResourceCardCatalog = ResourceCardCatalog.new(ScriptedCardGame.ARTISTS)
	# When each playable effect box is looked for among the effects played
	var never_played: Array[String] = []
	for card_id: StringName in catalog.card_ids():
		var card: CardDefinition = catalog.card(card_id)
		for effect_index: int in range(card.effects.size()):
			var effect_name: String = "%s effect %d" % [card_id, effect_index]
			if card.effects[effect_index].type != EffectDefinition.Type.PASSIVE and not effects_played.has(effect_name):
				never_played.append(effect_name)
	# Then every one of them was played in some golden game
	assert_eq(never_played, [] as Array[String], "Every playable effect box should be played in the golden games.")


func _golden_for(random_seed: int) -> GoldenReplay:
	# Plain-English implementation:
	# 1. Load the seed's golden file and assert it exists; return it (or null).
	var path: String = _game.golden_file_for(random_seed)
	var golden: GoldenReplay = load(path) as GoldenReplay if ResourceLoader.exists(path) else null
	assert_not_null(golden, "The golden file %s should exist; record it with tools/golden_replay/." % path)
	return golden
