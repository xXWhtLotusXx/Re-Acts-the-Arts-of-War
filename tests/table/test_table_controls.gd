extends GutTest

## Requirements for the host's controls at the table (step 4.6): remove a
## player, end a paused match, start a new lobby. The table takes no gameplay
## input (vetting rule V22).


# Requirement: the host can free a seat held by a phone that hasn't chosen an
# Artist; that phone is refused and closed, and its seat token forgotten.
func test_removing_a_squatter_frees_the_seat_and_closes_its_phone() -> void:
	# Given a public lobby with two phones seated, the second without an Artist
	# When the host removes seat 1
	# Then the second phone receives JOIN_REJECTED with REMOVED_BY_TABLE and is
	#   closed after the refusal delay
	# And the first phone receives a LOBBY_UPDATE with seat 1 empty
	# And a REJOIN with the removed seat token is refused as UNKNOWN_SEAT_TOKEN
	# And a new phone can take seat 1
	# And removing the creator's seat while CREATING goes back to
	#   WAITING_FOR_CREATOR
	fail_test("not implemented: step 4.6")


# Requirement: a player who has chosen an Artist can't be removed.
func test_a_player_with_an_artist_cannot_be_removed() -> void:
	# Given a lobby where seat 0 has chosen the Calligrapher
	# When the host tries to remove seat 0
	# Then it is refused and the phone stays seated and open
	fail_test("not implemented: step 4.6")


# Requirement: the host can end a match that stays paused; no winner, back to
# the lobby.
func test_ending_a_paused_match_goes_back_to_the_lobby() -> void:
	# Given a match paused because seat 1's phone dropped
	# When the host ends the match
	# Then seat 0's phone receives MATCH_ENDED_BY_TABLE then a LOBBY_UPDATE
	#   with seat 1 empty and no Artists chosen
	# And the stage is LOBBY
	# And the old seat 1 token is refused on REJOIN
	# And a new phone can join and a new match can start
	fail_test("not implemented: step 4.6")


# Requirement: a match being played can't be ended, replaced or emptied from
# the table.
func test_a_match_being_played_cannot_be_ended_or_replaced() -> void:
	# Given a match being played with both phones present
	# When the host tries to end it, to start a new lobby, and to remove seat 1
	# Then each is refused
	# And the stage stays PLAYING, both phones stay open, and no phone receives
	#   MATCH_ENDED_BY_TABLE or JOIN_REJECTED
	fail_test("not implemented: step 4.6")


# Requirement: after a finished match the host can start a new lobby.
func test_a_new_lobby_can_follow_a_finished_match() -> void:
	# Given a scripted match played to its end (FINISHED)
	# When the host starts a new lobby
	# Then both phones receive JOIN_REJECTED with REMOVED_BY_TABLE
	# And the stage is WAITING_FOR_CREATOR with a new session token
	fail_test("not implemented: step 4.6")


# Requirement: ending a paused match whose every phone has gone waits for a
# new creator rather than an empty lobby.
func test_ending_a_match_with_no_phone_left_waits_for_a_creator() -> void:
	# Given a match paused because both phones dropped
	# When the host ends the match
	# Then the stage is WAITING_FOR_CREATOR
	# And the next phone to join creates a lobby
	fail_test("not implemented: step 4.6")


# Requirement: a new lobby frees every seat and changes the QR code, so the
# old session token stops working.
func test_a_new_lobby_frees_every_seat_and_changes_the_qr_code() -> void:
	# Given a private lobby with two phones seated
	# When the host starts a new lobby
	# Then both phones receive JOIN_REJECTED with REMOVED_BY_TABLE and close
	# And the stage is WAITING_FOR_CREATOR with a new session token (the fixed
	#   test secrets number every ticket after the first, so it differs)
	# And a JOIN with the old session token is refused as WRONG_SESSION
	# And a JOIN with the new one creates the new lobby
	fail_test("not implemented: step 4.6")


# Requirement: the screen offers only the controls that apply now, and no
# gameplay control at all.
func test_the_controls_offer_only_what_applies_now() -> void:
	# Given the table controls over a coordinator
	# Then in a lobby with an Artist-less seat 1 they offer "Remove player 2"
	#   and "New lobby"
	# And while the match is played they offer nothing
	# And while it is paused they offer only "End the paused match"
	# And once it has finished they offer only "New lobby"
	fail_test("not implemented: step 4.6")
