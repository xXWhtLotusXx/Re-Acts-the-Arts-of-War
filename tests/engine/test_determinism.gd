extends GutTest

## The repeatability guards (step 1.6). Online rollback will depend on the game
## being a pure, repeatable calculation; these tests stay in the suite forever.
## Each was break-checked once when implemented.
##
## Results are compared with StepResult.fingerprint(), which covers the whole
## state (the pending question with its options in order included), the step's
## events and the rejection. When fingerprints differ, the events and question
## are compared too, so the failure says which part diverged.

const SEED: int = 81723
const BANNED_CALLS: Dictionary[String, String] = {
	"global random functions (randi, randf, randfn, randi_range, randf_range, rand_from_seed, randomize)": "\\brand(i|f|fn|i_range|f_range|_from_seed|omize)\\b",
	"seed(": "\\bseed\\s*\\(",
	".shuffle(": "\\.shuffle\\s*\\(",
	".pick_random(": "\\.pick_random\\s*\\(",
	"RandomNumberGenerator": "\\bRandomNumberGenerator\\b",
	"ClassDB.instantiate": "\\bClassDB\\.instantiate\\b",
	"Time.": "\\bTime\\.",
	"OS.get_ticks": "\\bOS\\.get_ticks",
	"OS.get_unix_time": "\\bOS\\.get_unix_time",
	"get_instance_id(": "\\bget_instance_id\\s*\\(",
	"Engine.get_singleton": "\\bEngine\\.get_singleton\\b",
	"a scene-tree base class (Node, Control, CanvasItem, Window, Viewport, SceneTree)": "\\bextends\\s+(Node\\w*|Control|CanvasItem|Window|Viewport|SceneTree)\\b",
	"get_tree(": "\\bget_tree\\s*\\(",
	"Engine.get_main_loop": "\\bEngine\\.get_main_loop\\b",
	"hash(": "\\bhash\\s*\\(",
	"await": "\\bawait\\b",
}
## Everything outside these is scanned, so engine or card code in a new folder
## is covered without anyone remembering to list it. The table and phone are
## presentation and may use the scene tree and clocks; android/ is Godot's own
## generated Android build template.
const UNSCANNED_FOLDERS: Array[String] = ["res://tests/", "res://addons/", "res://table/", "res://phone/", "res://tools/", "res://docs/", "res://.godot/", "res://android/"]
## Folders whose classes are saved inside GameState (state, and the question and
## event classes stored in it): none may declare a float or a float-based type.
const SAVED_DATA_FOLDERS: Array[String] = ["res://engine/state/", "res://engine/flow/"]
const FLOAT_DECLARATION: String = "\\b(float|PackedFloat32Array|PackedFloat64Array|Vector2|Vector3|Vector4|Color|Quaternion|Basis|Transform2D|Transform3D|Rect2|Plane|AABB)\\b|\\d\\.\\d|\\d[eE][+-]?\\d"
## Variant types built on floats; none may appear in saved state or events.
const FLOAT_TYPES: Array[int] = [TYPE_FLOAT, TYPE_VECTOR2, TYPE_VECTOR3, TYPE_VECTOR4, TYPE_COLOR, TYPE_QUATERNION,
		TYPE_BASIS, TYPE_TRANSFORM2D, TYPE_TRANSFORM3D, TYPE_RECT2, TYPE_PLANE, TYPE_AABB, TYPE_PROJECTION,
		TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY, TYPE_PACKED_VECTOR2_ARRAY, TYPE_PACKED_VECTOR3_ARRAY,
		TYPE_PACKED_VECTOR4_ARRAY, TYPE_PACKED_COLOR_ARRAY]

var _scripted: ScriptedMatch = ScriptedMatch.new()
var _scanner: SourceScanner = SourceScanner.new()
var _composition: EngineTestComposition = EngineTestComposition.new()


# Requirement: a match is fully defined by its setup and its answers; replaying
# them reproduces the identical result after every single answer.
func test_replay_gives_identical_results_after_every_answer() -> void:
	# Given a scripted match of six or more turns, with a coin flip, shuffled
	#   decks, two or more chains and some damage (seed 81723)
	var original: MatchSession = MatchSession.new(_composition.build_rules_engine(_scripted.catalog()))
	var original_results: Array[StepResult] = _play_to_the_end(original, _scripted.setup(SEED))
	_assert_the_match_is_substantial(original_results)

	# When a fresh session replays its setup and answer log
	var fresh: MatchSession = MatchSession.new(_composition.build_rules_engine(_scripted.catalog()))
	var replayed_results: Array[StepResult] = fresh.replay(original.setup(), original.command_log())

	# Then every replayed StepResult fingerprint (state, question with options
	#   in order, and events) equals the original's, answer by answer
	assert_eq(replayed_results.size(), original_results.size(), "The replay should have one result per original step.")
	# And nothing saved or reported holds a float, however it got there
	for step_index: int in range(original_results.size()):
		var float_paths: Array[String] = []
		_collect_float_paths(original_results[step_index].state.to_dict(), "state", float_paths)
		for event_index: int in range(original_results[step_index].events.size()):
			_collect_float_paths(original_results[step_index].events[event_index].to_dict(), "event %d" % event_index, float_paths)
		assert_eq(float_paths, [] as Array[String], "Step %d should hold no floats in its state or events." % step_index)
	for step_index: int in range(mini(replayed_results.size(), original_results.size())):
		if not _assert_same_step(replayed_results[step_index], original_results[step_index], "Replayed step %d" % step_index):
			return


# Requirement: restoring a saved state and continuing equals just continuing.
func test_restored_state_continues_identically() -> void:
	# Given the scripted match, played to the end
	var rules: RulesEngine = _composition.build_rules_engine(_scripted.catalog())
	var session: MatchSession = MatchSession.new(rules)
	var original_results: Array[StepResult] = _play_to_the_end(session, _scripted.setup(SEED))
	var answer_log: Array[Dictionary] = session.command_log()

	# When every one of its states is restored from to_dict(), as a fresh process
	#   would (a new engine around a new catalog, so no memory carries over), and
	#   given the answer the original was given next
	# Then the restored copy's next result matches the original's
	for step_index: int in range(answer_log.size()):
		var restored: GameState = GameState.from_dict(original_results[step_index].state.to_dict())
		var fresh_rules: RulesEngine = _composition.build_rules_engine(_scripted.catalog())
		var continued: StepResult = fresh_rules.apply_answer(restored, Command.from_dict(answer_log[step_index]["answer"]))
		if not _assert_same_step(continued, original_results[step_index + 1], "The step after restoring state %d" % step_index):
			return

	# And given the match paused in the middle of a chain, on a question an
	#   effect asked after it had already acted (so some of its events were
	#   already reported)
	var pause_index: int = -1
	for step_index: int in range(original_results.size()):
		var paused: GameState = original_results[step_index].state
		if not paused.chain.is_empty() and paused.open_resolution != null and paused.open_resolution.reported_event_count > 0:
			pause_index = step_index
			break
	assert_ne(pause_index, -1, "The scripted match should pause mid-chain after an effect has already reported events.")
	if pause_index == -1:
		return
	# When that state is restored in a fresh engine and receives every remaining answer
	var restored_match: GameState = GameState.from_dict(original_results[pause_index].state.to_dict())
	var restored_rules: RulesEngine = _composition.build_rules_engine(_scripted.catalog())
	# Then it matches the original after every answer, to the end of the match
	for step_index: int in range(pause_index + 1, original_results.size()):
		var continued_match: StepResult = restored_rules.apply_answer(restored_match, Command.from_dict(answer_log[step_index - 1]["answer"]))
		if not _assert_same_step(continued_match, original_results[step_index], "Restored step %d" % step_index):
			return
		restored_match = continued_match.state


# Requirement: applying an answer never changes the state it was given (pure
# rules), whether the answer is accepted or rejected, even after the returned
# state is used again or changed.
func test_apply_answer_leaves_its_input_state_unchanged() -> void:
	# Given every state of the scripted match, each with its fingerprint
	var rules: RulesEngine = _composition.build_rules_engine(_scripted.catalog())
	var state: GameState = rules.start_match(_scripted.setup(SEED)).state
	var mid_chain_state: GameState = null
	var answers_given: int = 0
	while state.outcome == GameState.Outcome.IN_PROGRESS and answers_given < ScriptedMatch.MAXIMUM_ANSWERS:
		var fingerprint_before: String = state.fingerprint()
		var question: PendingChoice = state.pending_choice
		# When rejected answers arrive (wrong player, stale question, option out of range)
		var rejected_answers: Array[Command] = [
			Command.new(1 - question.answering_player, question.choice_id, 0),
			Command.new(question.answering_player, question.choice_id - 1, 0),
			Command.new(question.answering_player, question.choice_id, question.options.size()),
		]
		for rejected: Command in rejected_answers:
			var rejected_result: StepResult = rules.apply_answer(state, rejected)
			assert_ne(rejected_result.rejection, StepResult.Rejection.NONE, "This answer should be rejected (answer %d)." % answers_given)
			# Then the input state is unchanged, even once the rejected result is changed
			assert_eq(state.fingerprint(), fingerprint_before, "A rejected answer should leave its input unchanged (answer %d)." % answers_given)
			_scribble_on(rejected_result.state)
			assert_eq(state.fingerprint(), fingerprint_before, "Changing a rejected result should leave its input unchanged (answer %d)." % answers_given)
		# And when the accepted answer is applied, the input is unchanged too
		var accepted: StepResult = rules.apply_answer(state, _scripted.answer_for(state))
		assert_eq(accepted.rejection, StepResult.Rejection.NONE, "The scripted answer should be accepted (answer %d)." % answers_given)
		assert_eq(state.fingerprint(), fingerprint_before, "An accepted answer should leave its input unchanged (answer %d)." % answers_given)
		assert_ne(accepted.state.fingerprint(), fingerprint_before, "An accepted answer should produce a different state (answer %d)." % answers_given)
		if mid_chain_state == null and not state.chain.is_empty():
			mid_chain_state = state
		state = accepted.state
		answers_given += 1

	# And given a state in the middle of a chain: a second answer applied to the
	#   first result, then the results changed by hand, still leave both the
	#   original and the first result as they were (no shared arrays or objects)
	assert_not_null(mid_chain_state, "The scripted match should pass through a building chain.")
	if mid_chain_state == null:
		return
	var original_fingerprint: String = mid_chain_state.fingerprint()
	var first: StepResult = rules.apply_answer(mid_chain_state, _scripted.answer_for(mid_chain_state))
	var first_fingerprint: String = first.state.fingerprint()
	var second: StepResult = rules.apply_answer(first.state, _scripted.answer_for(first.state))
	assert_eq(first.state.fingerprint(), first_fingerprint, "A second answer should leave the first result unchanged.")
	_scribble_on(second.state)
	assert_eq(first.state.fingerprint(), first_fingerprint, "Changing the second result should never change the first.")
	_scribble_on(first.state)
	assert_eq(mid_chain_state.fingerprint(), original_fingerprint, "Changing the first result should never change the original.")


# Requirement: engine and card-effect code use nothing random, time-based or
# scene-tree based outside the game's own seeded generator.
func test_engine_code_uses_no_banned_calls() -> void:
	# Given every .gd file in the project outside tests, add-ons, tools, docs and
	#   the table and phone presentation
	var scanned_paths: Array[String] = _scanner.scripts_under("res://", UNSCANNED_FOLDERS)
	assert_gt(scanned_paths.size(), 30, "The scan should find the engine's scripts.")
	assert_true(scanned_paths.has("res://engine/rules/react_rules_engine.gd"), "The scan should include the engine.")

	# When each is scanned, comments and text in quotes left out
	var violations: Array[String] = []
	var patterns: Dictionary[String, RegEx] = {}
	for call_name: String in BANNED_CALLS:
		patterns[call_name] = RegEx.create_from_string(BANNED_CALLS[call_name])
	var float_declaration: RegEx = RegEx.create_from_string(FLOAT_DECLARATION)
	for path: String in scanned_paths:
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		for line_index: int in range(lines.size()):
			var raw_line: String = lines[line_index]
			# Only lines that could match are stripped of comments and quotes.
			for call_name: String in patterns:
				if patterns[call_name].search(raw_line) != null and patterns[call_name].search(_scanner.code_only(raw_line)) != null:
					violations.append("%s:%d uses %s" % [path, line_index + 1, call_name])
			# And no class saved inside GameState declares a float or float-based value
			if _is_saved_data(path) and float_declaration.search(raw_line) != null and float_declaration.search(_scanner.code_only(raw_line)) != null:
				violations.append("%s:%d declares a float or float-based value" % [path, line_index + 1])

	# Then none contains a banned call, and the failure names the file and line
	assert_eq(violations, [] as Array[String], "Engine code should use only the game's own seeded generator, no clocks and no scene tree.")


# Requirement: Godot's global random seed has no effect on the engine, however
# a random call might be spelled.
func test_global_random_seed_has_no_effect_on_results() -> void:
	# Given the global generator really does differ between seed(1) and seed(2)
	seed(1)
	var first_global_draw: int = randi()
	seed(2)
	assert_ne(randi(), first_global_draw, "Seeds 1 and 2 should give the global generator different draws.")

	# When the scripted match is played once after seed(1) and once after seed(2)
	seed(1)
	var after_seed_one: Array[StepResult] = _play_to_the_end(MatchSession.new(_composition.build_rules_engine(_scripted.catalog())), _scripted.setup(SEED))
	seed(2)
	var after_seed_two: Array[StepResult] = _play_to_the_end(MatchSession.new(_composition.build_rules_engine(_scripted.catalog())), _scripted.setup(SEED))

	randomize()  # Leave the global generator as later tests would expect.

	# Then both produce identical results at every answer
	assert_eq(after_seed_two.size(), after_seed_one.size(), "Both plays should take the same number of steps.")
	for step_index: int in range(mini(after_seed_one.size(), after_seed_two.size())):
		if not _assert_same_step(after_seed_two[step_index], after_seed_one[step_index], "Step %d after seed(2)" % step_index):
			return


# --- Helpers ---

## Starts `session` and answers with the scripted policy until the game ends,
## returning the result of the start and of every answer.
func _play_to_the_end(session: MatchSession, setup: MatchSetup) -> Array[StepResult]:
	# Plain-English implementation:
	# 1. Start the session and keep the result.
	# 2. While the game is in progress and the answer limit is not passed, answer with the
	#    scripted policy, assert the answer is accepted, stop if it was rejected, else keep it.
	# 3. Assert the match finished and return every result.
	var results: Array[StepResult] = [session.start(setup)]
	while results.back().state.outcome == GameState.Outcome.IN_PROGRESS and results.size() <= ScriptedMatch.MAXIMUM_ANSWERS:
		var result: StepResult = session.apply(_scripted.answer_for(results.back().state))
		assert_eq(result.rejection, StepResult.Rejection.NONE, "Every scripted answer should be accepted.")
		if result.rejection != StepResult.Rejection.NONE:
			break
		results.append(result)
	assert_ne(results.back().state.outcome, GameState.Outcome.IN_PROGRESS, "The scripted match should finish.")
	return results


## Checks the scripted match exercises what the guards claim to cover.
func _assert_the_match_is_substantial(results: Array[StepResult]) -> void:
	# Plain-English implementation:
	# 1. Count chain resolutions, Artist hits and first-player choices across every event.
	# 2. Assert exactly one first-player choice, at least six turns, at least two chains
	#    and at least one hit.
	var chains: int = 0
	var hits: int = 0
	var coin_flips: int = 0
	for result: StepResult in results:
		for event: GameEvent in result.events:
			chains += 1 if event.kind == GameEvent.Kind.CHAIN_RESOLUTION_STARTED else 0
			hits += 1 if event.kind == GameEvent.Kind.ARTIST_DAMAGED else 0
			coin_flips += 1 if event.kind == GameEvent.Kind.FIRST_PLAYER_CHOSEN else 0
	assert_eq(coin_flips, 1, "The match should start with its first player chosen (by the setup's coin flip).")
	assert_true(results.back().state.turn_number >= 6, "The match should last at least six turns.")
	assert_true(chains >= 2, "The match should resolve at least two chains.")
	assert_true(hits >= 1, "The match should deal some damage.")


## Asserts two step results are identical; on a difference, also says whether the
## events, the pending question or the rest of the state differed. Returns
## whether they matched.
func _assert_same_step(actual: StepResult, expected: StepResult, label: String) -> bool:
	# Plain-English implementation:
	# 1. If the fingerprints match, return true.
	# 2. Otherwise compare events, question, state and rejection to show what differed.
	# 3. Fail the test and return false.
	if actual.fingerprint() == expected.fingerprint():
		return true
	assert_eq(_saved_events(actual), _saved_events(expected), "%s should report the same events." % label)
	assert_eq(_saved_question(actual), _saved_question(expected), "%s should ask the same question with the same options in order." % label)
	assert_eq(actual.state.to_dict(), expected.state.to_dict(), "%s should reach the same state." % label)
	assert_eq(actual.rejection, expected.rejection, "%s should have the same rejection." % label)
	fail_test("%s should have the same fingerprint as the original." % label)
	return false


func _saved_events(result: StepResult) -> Array[Dictionary]:
	# Plain-English implementation:
	# 1. Save each of the result's events as a dictionary and return them in order.
	var saved: Array[Dictionary] = []
	for event: GameEvent in result.events:
		saved.append(event.to_dict())
	return saved


func _saved_question(result: StepResult) -> Variant:
	# Plain-English implementation:
	# 1. Return null when no question is pending, otherwise the question's saved form.
	return null if result.state.pending_choice == null else result.state.pending_choice.to_dict()


## Changes a state deeply, as careless code holding a result might: element
## fields inside every container, not just the containers, so an object or
## dictionary shared with another state shows up.
func _scribble_on(state: GameState) -> void:
	# Plain-English implementation:
	# 1. Change every player's hand, deck, damage and Masterpiece supply.
	# 2. Change every unit's tokens and zone, every zone's tokens and a zone tile.
	# 3. Change every chain slot's target and source, and the Masterpiece slot owner.
	# 4. Advance the random number generator and change every queued trigger and
	#    its event.
	# 5. Change the pending question's options, if there is one.
	# 6. Change the open resolution's answers, source, fingerprints, starting state and
	#    triggering event (when it has one), if there is one.
	for player: PlayerState in state.players:
		player.hand.append(&"scribbled_card")
		player.deck.clear()
		player.damage += 1
		player.masterpiece_supply.append(9)
	for unit_id: int in state.units:
		state.units[unit_id].tokens[&"scribble"] = 9
		state.units[unit_id].zone = Vector2i(4, 4)
	for zone: Vector2i in state.board.zone_tokens:
		state.board.zone_tokens[zone][&"scribble"] = 1
	state.board.zone_tiles[Vector2i(0, 0)] = &"scribble"
	for slot: ChainSlot in state.chain.slots:
		slot.target_zone = Vector2i(4, 4)
		slot.source.card_id = &"scribbled_card"
	state.masterpiece.slot_owner[0] = 1
	state.random_number_generator.next_unsigned_32()
	for trigger: QueuedTrigger in state.queued_triggers:
		trigger.passive_index = 99
		trigger.event.public_details["scribble"] = true
	if state.pending_choice != null:
		for option: ChoiceOption in state.pending_choice.options:
			option.value["scribble"] = true
			option.description = "scribbled"
	if state.open_resolution != null:
		state.open_resolution.answers.append(99)
		state.open_resolution.source.card_id = &"scribbled_card"
		state.open_resolution.asked_choice_fingerprints.append("scribble")
		(state.open_resolution.starting_state["players"] as Array)[0]["damage"] = 99
		if state.open_resolution.triggering_event != null:
			state.open_resolution.triggering_event.public_details["scribble"] = true
		state.open_resolution.starting_state["turn_number"] = 99


func _is_saved_data(path: String) -> bool:
	# Plain-English implementation:
	# 1. Report whether `path` starts with any saved-data folder.
	for folder: String in SAVED_DATA_FOLDERS:
		if path.begins_with(folder):
			return true
	return false


## Every path inside `value` whose value is a float or float-based type.
func _collect_float_paths(value: Variant, path: String, float_paths: Array[String]) -> void:
	# Plain-English implementation:
	# 1. If the value is a float type, record `path`.
	# 2. If it is a dictionary, check each key and each value under an extended path.
	# 3. If it is an array, check each element under a path extended by its index.
	if FLOAT_TYPES.has(typeof(value)):
		float_paths.append(path)
	elif value is Dictionary:
		for key: Variant in value:
			_collect_float_paths(key, "%s key %s" % [path, key], float_paths)
			_collect_float_paths(value[key], "%s.%s" % [path, key], float_paths)
	elif value is Array:
		for index: int in range(value.size()):
			_collect_float_paths(value[index], "%s[%d]" % [path, index], float_paths)
