extends GutTest

## The whole connection stack on this machine (step 3.4): a table and two real
## Wi-Fi connections over loopback, playing a real match. Step 3.4 also runs
## this file 20 times in a row once, to rule out flakiness, and records the
## result in its commit.


# Requirement: a match played by two phones over the real connection is exactly
# the match the engine plays directly.
func test_two_phones_play_a_whole_match_over_loopback() -> void:
	# Given a MatchCoordinator with a LocalNetworkTableHost on 127.0.0.1
	#   (discovery port 0) and fixed secrets (seed 20261295), and two phones
	#   using LocalNetworkTableFinders asking 127.0.0.1 on that discovery port,
	#   each sending STILL_HERE as a phone does
	# When the first phone joins by the table's QR ticket and creates the private
	#   lobby "Friday Night" with the password "open sesame", the second finds it
	#   in its lobby list and joins with that password, they choose the
	#   Calligrapher and the Dancer, and they answer every question by the varied
	#   scripted answers until the game ends
	# Then at every step each phone's last VIEW_UPDATE equals view_for its
	#   player, and the step's fingerprint equals the one from playing the same
	#   setup and answers through a MatchSession directly
	# And the game ends the same way
	fail_test("not implemented: step 3.4")


# Requirement: broken or hostile input over the real connection is refused and
# never changes the match.
func test_broken_inputs_over_the_network_change_nothing() -> void:
	# Given a match in progress over loopback
	# When phones send, in turn: a JOIN with the wrong password; an answer to an
	#   old choice id; an option index past the end; an answer from the wrong seat
	#   (spoofing "player" in the payload); a duplicate answer after a rejoin;
	#   and a JOIN in another protocol version
	# Then each is refused with the matching rejection, and the state's
	#   fingerprint is unchanged by every one
	fail_test("not implemented: step 3.4")
