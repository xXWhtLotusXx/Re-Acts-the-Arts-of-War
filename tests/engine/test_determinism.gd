extends GutTest

## The repeatability guards (step 1.6). Online rollback will depend on the game
## being a pure, repeatable calculation; these tests stay in the suite forever.
## Each is break-checked once when implemented.


# Requirement: a match is fully defined by its setup and its answers; replaying
# them reproduces the identical result after every single answer.
func test_replay_gives_identical_results_after_every_answer() -> void:
	# Given a scripted six-turn match built from inline effects, with a coin
	#   flip, shuffled decks, two chains and some damage (seed 81723)
	# When a fresh session replays its setup and answer log
	# Then every replayed StepResult fingerprint (state, question with options
	#   in order, and events) equals the original's, answer by answer
	fail_test("not implemented: step 1.6")


# Requirement: restoring a saved state and continuing equals just continuing.
func test_restored_state_continues_identically() -> void:
	# Given the scripted match paused in the middle of a chain
	# When its state is restored from to_dict() and both copies receive the
	#   same remaining answers
	# Then their fingerprints match after every answer
	fail_test("not implemented: step 1.6")


# Requirement: applying an answer never changes the state it was given (pure
# rules), even after the returned state is used again.
func test_apply_answer_leaves_its_input_state_unchanged() -> void:
	# Given a state in the middle of a chain and its fingerprint
	# When an answer is applied, and a second answer is applied to the result
	# Then the original state's fingerprint is still exactly the same
	# And the first result's fingerprint changed
	fail_test("not implemented: step 1.6")


# Requirement: engine and card-effect code use nothing random, time-based or
# scene-tree based outside the game's own seeded generator.
func test_engine_code_uses_no_banned_calls() -> void:
	# Given every .gd file under res://engine/ and res://data/artists/
	# When each is scanned
	# Then none contains: randi, randf, randfn, randomize, seed(, .shuffle(,
	#   .pick_random(, RandomNumberGenerator, ClassDB.instantiate, Time.,
	#   OS.get_ticks, OS.get_unix_time, get_instance_id(, Engine.get_singleton,
	#   extends Node, get_tree(, await
	# And no state class declares a float variable
	# And the failure message names the file and line
	fail_test("not implemented: step 1.6")


# Requirement: Godot's global random seed has no effect on the engine, however
# a random call might be spelled.
func test_global_random_seed_has_no_effect_on_results() -> void:
	# Given the scripted match
	# When it is played once after seed(1) and once after seed(2)
	# Then both produce identical fingerprints at every answer
	fail_test("not implemented: step 1.6")
