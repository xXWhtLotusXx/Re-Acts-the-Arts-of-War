class_name CommandLogFormatter
extends RefCounted

## Debugging only: turns logged index-based answers into readable lines, for
## example `#42 Player 2 CHOOSE_ZONE -> (3, 4) "Choose a zone containing a Scale"`.
## It reads only the logged questions; the engine never depends on it (decision C).


func format_entry(entry_number: int, entry: Dictionary) -> String:
	# Plain-English implementation:
	# 1. Read the logged question and answer from `entry`.
	# 2. Find the chosen option by the answer's option_index in the question's
	#    options.
	# 3. Return "#<entry_number> Player <answer.player + 1> <question kind name>
	#    -> <option value in readable form> \"<question prompt>\"", where a zone
	#    prints as (x, y), a card as its id, a direction by name, Pass as Pass.
	var question: Dictionary = entry["question"]
	var answer: Dictionary = entry["answer"]
	var chosen: Dictionary = question["options"][answer["option_index"]]
	return "#%d Player %d %s -> %s \"%s\"" % [
		entry_number,
		answer["player"] + 1,
		PendingChoice.Kind.keys()[question["kind"]],
		_readable(chosen),
		question["prompt"],
	]


## The whole log, one line per answer, preceded by the setup.
func format_log(setup: MatchSetup, logged_answers: Array[Dictionary]) -> String:
	# Plain-English implementation:
	# 1. First line: "SETUP <artist ids>, seed <seed>, first player <selection>".
	# 2. Then format_entry for each entry in logged_answers, numbered from 1, joined by newlines.
	var lines: Array[String] = ["SETUP %s vs %s, seed %d, first player %s" % [
		setup.player_one_artist_id,
		setup.player_two_artist_id,
		setup.random_seed,
		RuleSettings.FirstPlayerSelection.keys()[setup.settings.first_player_selection],
	]]
	for entry_index: int in range(logged_answers.size()):
		lines.append(format_entry(entry_index + 1, logged_answers[entry_index]))
	return "\n".join(lines)


## An option by its value: a zone as (x, y), a card by its id, a direction by
## name, a pass as Pass; anything else by its description.
func _readable(option: Dictionary) -> String:
	# Plain-English implementation:
	# 1. A value with a zone: return it as (x, y).
	# 2. A Pass: return "Pass".
	# 3. A value with a card id: return the id.
	# 4. A value with a direction: return the direction's name.
	# 5. Anything else: return the option's description.
	var value: Dictionary = option["value"]
	if value.has("zone"):
		var zone: Vector2i = value["zone"]
		return "(%d, %d)" % [zone.x, zone.y]
	if value.get("play_or_pass") == ChainRules.PlayOrPass.PASS:
		return "Pass"
	if value.has("card_id"):
		return String(value["card_id"])
	if value.has("direction"):
		return Direction.Kind.keys()[value["direction"]]
	return option["description"]
