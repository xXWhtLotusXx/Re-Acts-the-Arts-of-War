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
	assert(false, "not implemented: step 1.2")
	return ""


## The whole log, one line per answer, preceded by the setup.
func format_log(setup: MatchSetup, logged_answers: Array[Dictionary]) -> String:
	# Plain-English implementation:
	# 1. First line: "SETUP <artist ids>, seed <seed>, first player <selection>".
	# 2. Then format_entry for each entry in logged_answers, numbered from 1, joined by newlines.
	assert(false, "not implemented: step 1.2")
	return ""
