extends GutTest

## Requirements for running effects that ask questions mid-resolution (step 1.4,
## re-run with recorded answers). Every expected result here is written out
## literally, so the runner can't pass by agreeing with itself.


# Requirement: an effect with three questions produces exactly its events once,
# and the random number generator advances exactly as the effect directs.
func test_three_question_effect_produces_exact_events_and_random_advance() -> void:
	# Given an inline effect that: chooses a unit, draws one random number,
	#   chooses a direction, moves the unit 1 space, chooses yes or no, and on
	#   yes adds 1 Ink to the unit
	# When it is resolved with answers [unit 7, RIGHT, yes]
	# Then the events are exactly: UNIT_MOVED (7, right), TOKENS_ADDED (7, ink, 1)
	# And the generator advanced by exactly 1 draw from its starting position
	# And the final state equals a hand-written expected state
	fail_test("not implemented: step 1.4")


# Requirement: a later question can depend on an earlier answer.
func test_branching_effect_asks_the_second_question_only_on_yes() -> void:
	# Given an inline effect: "may I move a unit? If yes, choose a unit"
	# When answered "no"
	# Then the resolution finishes after one question
	# And when answered "yes", a CHOOSE_UNIT question follows
	fail_test("not implemented: step 1.4")


# Requirement: a trigger fired mid-effect resolves at once and may ask the
# opponent; its question comes in order (rulebook: passives interrupt).
func test_nested_trigger_asks_the_opponent_mid_resolution() -> void:
	# Given Player 2's Artist has an inline passive: "when a unit enters (2, 2),
	#   I choose yes or no; on yes, I deal 1 damage to (2, 2)"
	# And Player 1's effect moves a unit into (2, 2) and then adds 1 Ink to it
	# When Player 1's effect resolves
	# Then the next question is CHOOSE_YES_OR_NO answered by Player 2
	# And after Player 2 answers yes, the hit lands before the Ink is added
	fail_test("not implemented: step 1.4")


# Requirement: across a resolution stopped and restarted several times, each
# event is reported exactly once and the count stays in step.
func test_each_event_is_reported_exactly_once_across_answers() -> void:
	# Given an inline effect that moves a unit, asks a first question, moves it
	#   again, asks a second question, and moves it a third time
	# When it starts, then the first answer is given, then the second
	# Then the three StepResults report exactly one UNIT_MOVED each, in order,
	#   with no repeats
	# And after the first two steps the open record's reported_event_count is
	#   1 and then 2, and after the third the record is closed
	fail_test("not implemented: step 1.4")


# Requirement: "any number" choices are a repeated pick-one-or-done question.
func test_pick_one_or_done_repeats_until_done() -> void:
	# Given an inline effect: "remove any number of Scales, one zone at a time"
	#   with Scales in (1, 1), (2, 2) and (3, 3)
	# When the answers are (2, 2), then (1, 1), then Done
	# Then Scales remain only in (3, 3), and each question listed the remaining
	#   zones followed by Done
	fail_test("not implemented: step 1.4")


# Requirement: when a run stops on a question, what happened before it stays and
# is reported once; nothing after it happens.
func test_actions_before_a_question_stay_and_actions_after_it_do_nothing() -> void:
	# Given an inline effect: move a unit from (1, 1) to (1, 2), choose a zone,
	#   then add Ink to the unit and deal damage to the chosen zone
	# When it runs with no answers
	# Then the outcome is not finished and its question is the zone question
	# And the unit is at (1, 2) with no Ink, nobody took damage
	# And the only event is UNIT_MOVED (1, 1) -> (1, 2)
	# And when the zone is answered and the run repeats, the events reported
	#   are only TOKENS_ADDED and the hit, never UNIT_MOVED again
	fail_test("not implemented: step 1.4")


# Requirement: every re-run reproduces the earlier runs exactly: each run's full
# event sequence begins with exactly the previous run's full sequence, and the
# effect's questions and a nested trigger's questions draw from one answer list
# in the order they happen.
func test_each_rerun_reproduces_the_previous_run_events_exactly() -> void:
	# Given an inline effect that moves a unit into a zone watched by Player 2's
	#   passive (which asks Player 2 yes or no), then asks Player 1 a direction,
	#   then moves again
	# When it starts, Player 2 answers yes, then Player 1 answers RIGHT
	# Then the answers recorded are [yes, RIGHT] in that order
	# And each run's full event list (before filtering) starts with the previous
	#   run's full event list, event for event
	fail_test("not implemented: step 1.4")


# Requirement: after a stop, verbs change nothing even when card code branches on
# a stand-in value and calls them anyway.
func test_verbs_after_a_stop_change_nothing_even_when_code_uses_stand_ins() -> void:
	# Given an inline effect that chooses a unit, then (using whatever unit it
	#   got back) removes it, damages its zone and adds tokens to it
	# When it runs with no answers
	# Then no unit was removed, no hit landed and no tokens were added
	# And no event after the question was recorded
	fail_test("not implemented: step 1.4")


# Requirement: events keep one deterministic order: a trigger's events come right
# after the event that fired it, before the outer effect's next action.
func test_trigger_events_come_right_after_the_event_that_fired_them() -> void:
	# Given a passive: "when a unit enters (1, 1), add 1 Scale to (1, 1)"
	# And an effect that moves a unit into (1, 1), then exhausts it
	# When the effect resolves
	# Then the events are exactly: UNIT_MOVED into (1, 1), TOKENS_ADDED (Scale,
	#   (1, 1)), UNIT_EXHAUSTED, in that order
	fail_test("not implemented: step 1.4")


# Requirement: a setup behaviour may ask a question; setup pauses and continues
# after the answer.
func test_artist_setup_can_pause_on_a_question_and_resume() -> void:
	# Given Player 1's Artist setup asks "where do I summon my spirit?"
	# When the match starts
	# Then the first question is that zone question for Player 1, with no hands
	#   dealt yet, and the open resolution names Player 1 as its controller
	# And after it is answered, Player 2's setup runs, then hands are dealt
	# And replaying the same setup and answer in a fresh session gives the same
	#   fingerprint at every step
	fail_test("not implemented: step 1.4")


# Requirement: an open resolution exists exactly when the pending question was
# raised by one, and is closed before any other question is asked.
func test_open_resolution_exists_exactly_while_its_question_is_pending() -> void:
	# Given a scripted match covering setup questions, cost questions,
	#   mid-effect questions, trigger questions, Masterpiece questions and
	#   play-or-pass questions
	# When the state is checked after every answer
	# Then whenever the pending question came from a resolution, open_resolution
	#   is set and names that resolution
	# And whenever it is a Masterpiece or play-or-pass question, open_resolution
	#   is null
	fail_test("not implemented: step 1.4")


# Requirement: running a resolution never changes the record it was given.
func test_runner_leaves_the_record_unchanged() -> void:
	# Given a resolution record and its to_dict()
	# When the runner runs it
	# Then the record's to_dict() is unchanged
	fail_test("not implemented: step 1.4")
