extends GutTest

## Requirements for showing plays and whose turn it is to answer (step 4.5;
## the user, 2026-12-06: "the other player should be able to see what card was
## played up on the shared screen", and a sign on the shared screen "that they
## need to check their device/controller").


# Requirement: every card played is shown big on the shared screen.
func test_a_played_card_is_shown_big() -> void:
	# Given the test table in a scripted match
	# When the events of the first card played to the chain are presented
	# Then the announcement shows that card's face with "Player N plays" and
	#   its chain slot
	# And afterwards the card lies in that chain slot
	fail_test("not implemented: step 4.5")


# Requirement: a face-down play shows only the card back (ruling R6).
# No implemented Artist plays face down yet (the Fortune Teller will), so the
# event is built here, as the table would see it; that Artist's pull request
# must make the engine keep the card id out of the public event and test it
# through GameEvent.as_seen_by(GameView.TABLE).
func test_a_face_down_play_shows_only_the_card_back() -> void:
	# Given the test table
	# When a CARD_PLAYED_TO_CHAIN event as the table sees a face-down play
	#   (its card id blanked) is presented
	# Then the announcement and the chain slot show the card back
	# And no card's face is shown
	fail_test("not implemented: step 4.5")


# Requirement: while a player has a question to answer, the table shows
# "Player N, check your controller", and never the question's options.
func test_a_pending_question_shows_the_banner_and_no_options() -> void:
	# Given the test table in a scripted match where player 1 is asked to react
	#   to a card
	# When that view is presented
	# Then the banner names player 1
	# And no text on the screen contains any option's label or the prompt's
	#   card choices
	fail_test("not implemented: step 4.5")


# Requirement: the banner clears once the question is answered, and follows
# the next question to its player.
func test_the_banner_follows_the_questions() -> void:
	# Given the banner naming player 1
	# When player 1 answers and the next view has a question for player 0
	# Then the banner names player 0
	# And when the match ends the banner is cleared
	fail_test("not implemented: step 4.5")


# Requirement: every card of an implemented Artist has a face to show.
func test_every_card_has_a_face() -> void:
	# Given the card catalog and the visuals for the Calligrapher and the Dancer
	# When each of their cards is looked up in its Artist's card faces
	# Then each has a face, and the missing ones are listed by id
	# And each Artist has a card back
	fail_test("not implemented: step 4.5")
