extends SceneTree

## Records the golden replays again: plays each scripted Calligrapher versus
## Dancer game (ScriptedCardGame.GOLDEN_SEEDS) and saves it over its file in
## tests/cards/golden/. Run it only when a change is meant to alter how those
## games play, and say so in the commit. This script is the tool's entry point,
## so it may create the classes it uses.


func _initialize() -> void:
	# Plain-English implementation:
	# 1. Play every golden game first.
	# 2. If any had an answer rejected or never finished, report it, record
	#    nothing, and quit with exit code 1.
	# 3. Otherwise save each record over its golden file and report it; quit with
	#    exit code 1 if a save failed, else 0.
	var game: ScriptedCardGame = ScriptedCardGame.new()
	var replays: Array[GoldenReplay] = []
	for random_seed: int in ScriptedCardGame.GOLDEN_SEEDS:
		var replay: GoldenReplay = game.play(random_seed)
		if replay.rejected_answers > 0 or replay.outcome == GameState.Outcome.IN_PROGRESS:
			push_error("Nothing recorded: seed %d had %d rejected answers and ended %s after %d answers." % [
				random_seed, replay.rejected_answers, GameState.Outcome.keys()[replay.outcome], replay.answers_given])
			quit(1)
			return
		replays.append(replay)
	for replay: GoldenReplay in replays:
		var path: String = game.golden_file_for(replay.random_seed)
		var saved: Error = ResourceSaver.save(replay, path)
		if saved != OK:
			push_error("Could not save %s: %s" % [path, error_string(saved)])
			quit(1)
			return
		print("Recorded %s: %d answers, outcome %s, steps SHA-256 %s" % [
			path, replay.answers_given, GameState.Outcome.keys()[replay.outcome], replay.steps_sha256])
	quit(0)
