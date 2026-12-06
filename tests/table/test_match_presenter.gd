extends GutTest

## Requirements for driving the table from the table's view and events (step
## 4.2): the smoke test of the plan's verification.


# Requirement: a whole scripted match, presented event by event, drains, and
# the table then shows exactly the final view.
func test_a_scripted_match_drains_and_the_table_matches_the_final_view() -> void:
	# Given the test table and a live scripted Calligrapher against Dancer
	#   match (the first golden seed)
	# When the match is played through the presenter to its end
	# Then the presenter is idle
	# And every unit in the final view stands in its zone, exhausted or not as
	#   the view says, and no other character stands on the board
	# And every zone shows the view's tokens
	# And the card rows show the view's chain and Masterpiece row
	fail_test("not implemented: step 4.2")


# Requirement: a view shown at once (the first view, or after a reload)
# settles with no animation left.
func test_a_view_shown_at_once_needs_no_animation() -> void:
	# Given the test table and a scripted match 40 answers in
	# When its view is shown at once
	# Then the presenter is idle without advancing
	# And the units, tokens and card rows match that view
	fail_test("not implemented: step 4.2")


# Requirement: the presenter shows events one at a time; the next waits for
# the motions of the one before.
func test_events_are_shown_one_at_a_time() -> void:
	# Given the test table showing a match's first view
	# When the events of an answer that moves a unit are presented
	# Then the presenter is not idle after one frame
	# And it is idle once enough frames for the slide have passed
	fail_test("not implemented: step 4.2")


# Requirement: the table's code sees only the table's view and events: it
# never reads the game state, the session or another player's view (vetting
# rule V22).
func test_table_code_never_reads_the_game_state() -> void:
	# Given every script under table/ except the composition root
	# When each is searched (comments and quoted text left out) for GameState,
	#   MatchSession, RulesEngine and view_for(
	# Then nothing is found, and each finding names the file and line
	fail_test("not implemented: step 4.2")
