class_name ScriptedCardGame
extends RefCounted

## The Calligrapher against the Dancer with their real cards, answered by the
## varied scripted answers until the game ends: the games behind the golden
## replays (step 2.5).

## Far more answers than the game needs; a game still going here never ends.
const MAXIMUM_ANSWERS: int = 3000
const ARTISTS: Array[StringName] = [&"calligrapher", &"dancer"]
## The seeds of the golden games. No single game plays every card effect (the
## Ascended Calligrapher's A and B are rare: she usually detonates and Descends
## at once), so these three were chosen from 200 seeds as the fewest whose games
## together play every playable effect box; a test checks they still do.
const GOLDEN_SEEDS: Array[int] = [20261295, 20261311, 20261348]

var _composition: EngineTestComposition = EngineTestComposition.new()
var _answers: AnswerPolicy = VariedScriptedAnswers.new()
var _formatter: CommandLogFormatter = CommandLogFormatter.new()


func setup(random_seed: int) -> MatchSetup:
	# Plain-English implementation:
	# 1. Return the Calligrapher as Player 1 against the Dancer, the given seed,
	#    and a coin flip for the first player.
	return MatchSetup.new(ARTISTS[0], ARTISTS[1], random_seed, RuleSettings.new(RuleSettings.FirstPlayerSelection.COIN_FLIP))


## Where the golden replay of the game with `random_seed` is kept.
func golden_file_for(random_seed: int) -> String:
	# Plain-English implementation:
	# 1. Return the golden folder's file named after the seed.
	return "res://tests/cards/golden/calligrapher_versus_dancer_seed_%d.tres" % random_seed


## Plays the game with `random_seed` and returns its record.
func play(random_seed: int) -> GoldenReplay:
	# Plain-English implementation:
	# 1. Load both Artists' real cards and start a match session over the real
	#    rules engine.
	# 2. Answer every question with the varied scripted answers until the game is
	#    over, MAXIMUM_ANSWERS have been given, or an answer is rejected (counted,
	#    and the game stops: a scripted answer should never be rejected).
	# 3. Hash every step's fingerprint, in order, into one SHA-256.
	# 4. List every effect box played (from the play-or-pass answers in the
	#    command log), each once, sorted.
	# 5. Return the setup, the number of answers, the rejections, the outcome, the
	#    hash, the effects played and the readable command log as a GoldenReplay.
	var catalog: ResourceCardCatalog = ResourceCardCatalog.new(ARTISTS)
	var session: MatchSession = MatchSession.new(_composition.build_rules_engine(catalog))
	var match_setup: MatchSetup = setup(random_seed)
	var hashing: HashingContext = HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	var result: StepResult = session.start(match_setup)
	hashing.update(result.fingerprint().to_utf8_buffer())
	var answers_given: int = 0
	var rejected_answers: int = 0
	while result.state.outcome == GameState.Outcome.IN_PROGRESS and answers_given < MAXIMUM_ANSWERS:
		result = session.apply(_answers.answer_for(result.state))
		hashing.update(result.fingerprint().to_utf8_buffer())
		answers_given += 1
		if result.rejection != StepResult.Rejection.NONE:
			rejected_answers += 1
			break
	var replay: GoldenReplay = GoldenReplay.new()
	replay.player_one_artist_id = match_setup.player_one_artist_id
	replay.player_two_artist_id = match_setup.player_two_artist_id
	replay.random_seed = match_setup.random_seed
	replay.first_player_selection = match_setup.settings.first_player_selection
	replay.answers_given = answers_given
	replay.rejected_answers = rejected_answers
	replay.outcome = result.state.outcome
	replay.steps_sha256 = hashing.finish().hex_encode()
	replay.command_log = _formatter.format_log(match_setup, session.command_log())
	replay.effects_played = _effects_played(session.command_log())
	return replay


func _effects_played(logged_answers: Array[Dictionary]) -> Array[String]:
	# Plain-English implementation:
	# 1. For each logged answer, look up the chosen option's value.
	# 2. Keep "<card id> effect <index>" for every play (not a pass), each once.
	# 3. Return them sorted.
	var played: Dictionary[String, bool] = {}
	for entry: Dictionary in logged_answers:
		var question: Dictionary = entry["question"]
		var value: Dictionary = question["options"][entry["answer"]["option_index"]]["value"]
		if value.get("play_or_pass") == ChainRules.PlayOrPass.PLAY:
			played["%s effect %d" % [value["card_id"], value["effect_index"]]] = true
	var names: Array[String] = []
	names.assign(played.keys())
	names.sort()
	return names
