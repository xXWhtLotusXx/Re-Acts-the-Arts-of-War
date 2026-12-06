extends GutTest

## Requirements for game state as plain, serializable data (step 1.1).

var examples: StateExamples = StateExamples.new()


# Requirement: a state restored from its own to_dict() is identical, including
# units, tokens, hands, decks, the chain, the Masterpiece zone and the generator.
func test_state_round_trips_through_to_dict() -> void:
	# Given a mid-game state built in this test's support: two Artists and a
	#   summon on the board, Ink on a unit, two Scales in a zone, cards in hands
	#   and decks, a chain slot with a target zone, a Masterpiece card placed, the
	#   generator advanced, and an open resolution with two recorded answers
	var original_state: GameState = examples.mid_game_state()
	# When it is restored from its own to_dict()
	var restored_state: GameState = GameState.from_dict(original_state.to_dict())
	# Then the restored state's fingerprint equals the original's
	assert_eq(restored_state.fingerprint(), original_state.fingerprint(),
			"A state restored from its own to_dict() should be identical.")
	assert_eq(restored_state.to_dict(), original_state.to_dict(),
			"A restored state should serialize to exactly the same dictionary.")


# Requirement: every field of every class saved inside GameState is saved; a
# field added later but forgotten in to_dict() is caught here, not as a desync.
func test_every_script_variable_appears_in_to_dict() -> void:
	# Given every class that is saved inside GameState: the engine/state classes
	#   and the two flow classes stored in it (the pending question's classes)
	var state: GameState = examples.mid_game_state()
	var saved_objects: Array[Object] = [
		state, state.players[0], state.units[1], state.board, state.chain,
		state.chain.slots[0], state.masterpiece, state.open_resolution,
		state.chain.slots[0].source, state.open_resolution.source,
		state.random_number_generator, state.pending_choice, state.pending_choice.options[0],
		state.queued_triggers[0],
	]
	# (Explicit exclusion list: no variable is deliberately left unsaved today.)
	var deliberately_unsaved_variables: Array[String] = []
	# When its script variables are compared with the keys of its to_dict()
	for saved_object: Object in saved_objects:
		var saved_keys: Array = saved_object.call("to_dict").keys()
		for property: Dictionary in saved_object.get_property_list():
			var is_script_variable: bool = (property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0
			if not is_script_variable or deliberately_unsaved_variables.has(property["name"]):
				continue
			# Then every variable appears as a key
			assert_true(saved_keys.has(property["name"]),
					"%s.%s should be saved by to_dict()." % [saved_object.get_script().get_global_name(), property["name"]])


# Requirement: equal states produce identical bytes regardless of the order in
# which they were built (var_to_bytes keeps dictionary insertion order).
func test_fingerprint_ignores_construction_order() -> void:
	# Given two states with the same units, added in opposite orders, and the
	#   same zone tokens, added in opposite orders
	var first_state: GameState = examples.mid_game_state()
	var second_state: GameState = examples.mid_game_state()
	second_state.units.clear()
	second_state.units[3] = first_state.units[3]
	second_state.units[2] = first_state.units[2]
	second_state.units[1] = first_state.units[1]
	first_state.board.zone_tokens[Vector2i(0, 5)] = {&"scale": 1, &"block": 1}
	first_state.board.zone_tokens[Vector2i(4, 2)] = {&"scale": 3}
	second_state.board.zone_tokens.clear()
	second_state.board.zone_tokens[Vector2i(4, 2)] = {&"scale": 3}
	second_state.board.zone_tokens[Vector2i(0, 5)] = {&"block": 1, &"scale": 1}
	second_state.board.zone_tokens[Vector2i(1, 3)] = {&"scale": 2}
	# When both are fingerprinted
	# Then the fingerprints are equal
	assert_eq(second_state.fingerprint(), first_state.fingerprint(),
			"States with the same contents built in a different order should have equal fingerprints.")


# Requirement: a different state has a different fingerprint (sensitivity control).
func test_fingerprint_changes_when_state_changes() -> void:
	# Given a state and a copy of it
	var original_state: GameState = examples.mid_game_state()
	var changed_state: GameState = original_state.copy()
	# When one unit in the copy is exhausted
	changed_state.units[2].is_exhausted = true
	# Then the two fingerprints differ
	assert_ne(changed_state.fingerprint(), original_state.fingerprint(),
			"Exhausting a unit should change the state's fingerprint.")


# Requirement: state holds no floats, which can differ across platforms.
func test_serialized_state_contains_no_floats() -> void:
	# Given the mid-game state, a copy restored from it, and every view of it
	var state: GameState = examples.mid_game_state()
	var serialized_forms: Dictionary = {
		"state": state.to_dict(),
		"restored state": GameState.from_dict(state.to_dict()).to_dict(),
		"player 1 view": state.view_for(0).visible_state,
		"player 2 view": state.view_for(1).visible_state,
		"table view": state.view_for(GameView.TABLE).visible_state,
	}
	for form_name: String in serialized_forms:
		# When every value is visited recursively
		var float_paths: Array[String] = []
		_collect_float_paths(serialized_forms[form_name], form_name, float_paths)
		# Then none is of type float
		assert_eq(float_paths, [] as Array[String], "The %s should contain no floats." % form_name)


# Requirement: a match in progress always has exactly one pending question and
# no more; a finished match has none and nothing left open.
func test_pending_question_exists_exactly_while_the_match_is_in_progress() -> void:
	# Given a match driven through a scripted game until it ends
	var scripted: ScriptedMatch = ScriptedMatch.new()
	var rules: RulesEngine = EngineTestComposition.new().build_rules_engine(scripted.catalog())
	var result: StepResult = rules.start_match(scripted.setup(81723))
	var answers_given: int = 0
	# When the state is checked after every answer
	while true:
		var state: GameState = result.state
		if state.outcome == GameState.Outcome.IN_PROGRESS:
			# Then while the outcome is IN_PROGRESS a pending question exists
			assert_not_null(state.pending_choice, "A match in progress should always be waiting on a question (answer %d)." % answers_given)
			if state.pending_choice == null or answers_given >= ScriptedMatch.MAXIMUM_ANSWERS:
				break
			result = rules.apply_answer(state, scripted.answer_for(state))
			assert_eq(result.rejection, StepResult.Rejection.NONE, "Every scripted answer should be accepted (answer %d)." % answers_given)
			if result.rejection != StepResult.Rejection.NONE:
				break
			answers_given += 1
			continue
		# And once the outcome is decided: the phase is GAME_OVER, there is no
		#   pending question and no open resolution
		assert_eq(state.phase, Phase.Kind.GAME_OVER, "A finished match should be in the GAME_OVER phase.")
		assert_null(state.pending_choice, "A finished match should ask nothing.")
		assert_null(state.open_resolution, "A finished match should have nothing left open.")
		break
	assert_ne(result.state.outcome, GameState.Outcome.IN_PROGRESS, "The scripted match should finish within %d answers." % ScriptedMatch.MAXIMUM_ANSWERS)


# Requirement: copy() is deep: changing the copy never changes the original.
func test_copy_is_independent_of_the_original() -> void:
	# Given a state and its copy()
	var original_state: GameState = examples.mid_game_state()
	var original_fingerprint: String = original_state.fingerprint()
	var copied_state: GameState = original_state.copy()
	# When the copy's units, hand and chain are changed
	copied_state.units[1].tokens[&"ink"] = 9
	copied_state.players[0].hand.append(&"extra_card")
	copied_state.chain.slots[0].target_zone = Vector2i(0, 0)
	copied_state.open_resolution.answers.append(5)
	# Then the original's fingerprint is unchanged
	assert_eq(original_state.fingerprint(), original_fingerprint,
			"Changing a copy should never change the original state.")


func _collect_float_paths(value: Variant, path: String, float_paths: Array[String]) -> void:
	# Plain-English implementation:
	# 1. If the value is a float, record `path`.
	# 2. If it is a dictionary, check each value under a path extended by its key.
	# 3. If it is an array, check each element under a path extended by its index.
	if value is float:
		float_paths.append(path)
	elif value is Dictionary:
		for key: Variant in value:
			_collect_float_paths(value[key], "%s.%s" % [path, key], float_paths)
	elif value is Array:
		for index: int in range(value.size()):
			_collect_float_paths(value[index], "%s[%d]" % [path, index], float_paths)
