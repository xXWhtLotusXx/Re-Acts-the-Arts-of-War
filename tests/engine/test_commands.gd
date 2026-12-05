extends GutTest

## Requirements for answering questions (step 1.2).


# Requirement: an answer from the wrong player is rejected and changes nothing.
func test_answer_from_the_wrong_player_is_rejected() -> void:
	# Given a question for Player 1
	# When Player 2 answers it
	# Then the result is rejected as WRONG_PLAYER, with no events
	# And the returned state's fingerprint equals the original's
	fail_test("not implemented: step 1.2")


# Requirement: a rejected answer in the middle of a resolution leaves the open
# record, the pending question and the event count exactly as they were.
func test_rejected_answer_mid_resolution_changes_nothing() -> void:
	# Given a resolution paused on its second question
	# When an out-of-range answer arrives
	# Then it is rejected, and the returned state's open resolution (answers and
	#   reported_event_count included), pending question and fingerprint equal
	#   the original's
	fail_test("not implemented: step 1.2")


# Requirement: an answer to an old question is rejected.
func test_answer_to_a_stale_question_is_rejected() -> void:
	# Given a question with choice_id N
	# When an answer arrives for choice_id N - 1
	# Then the result is rejected as STALE_CHOICE and the state is unchanged
	fail_test("not implemented: step 1.2")


# Requirement: an option index outside the options is rejected.
func test_out_of_range_option_is_rejected() -> void:
	# Given a question with 3 options
	# When answers arrive with option_index -1 and 3
	# Then both are rejected as OPTION_OUT_OF_RANGE and the state is unchanged
	fail_test("not implemented: step 1.2")


# Requirement: after the game ends, answers are rejected.
func test_answer_after_game_over_is_rejected() -> void:
	# Given a finished match
	# When any answer arrives
	# Then it is rejected as GAME_ALREADY_OVER
	fail_test("not implemented: step 1.2")


# Requirement: the debug formatter prints answers by value (decision C).
func test_log_formatter_prints_answers_by_value() -> void:
	# Given a logged CHOOSE_ZONE question for Player 2 whose option 1 is zone
	#   (3, 4), prompt "Choose a zone containing a Scale", answered with index 1
	# When the entry is formatted as entry 42
	# Then the line reads exactly:
	#   #42 Player 2 CHOOSE_ZONE -> (3, 4) "Choose a zone containing a Scale"
	fail_test("not implemented: step 1.2")


# Requirement: the formatter prints a whole match, setup first.
func test_log_formatter_prints_setup_then_numbered_answers() -> void:
	# Given a setup and a log of 3 answers
	# When the whole log is formatted
	# Then line 1 starts with "SETUP" and names both Artists and the seed
	# And lines 2 to 4 start with "#1 ", "#2 " and "#3 "
	fail_test("not implemented: step 1.2")
