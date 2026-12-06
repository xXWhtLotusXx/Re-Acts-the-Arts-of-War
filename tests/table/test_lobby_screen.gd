extends GutTest

## Requirements for the table's lobby screen (step 4.1).


# Requirement: the lobby shows the QR text it gets from the JoinMethod and
# never builds it itself (vetting rule V23).
func test_the_lobby_shows_the_qr_text_the_join_method_makes() -> void:
	# Given a table opened over in-memory phones, and the QR code join method
	# When the lobby screen is shown the coordinator's summary and the join
	#   method's QR text for the coordinator's ticket
	# Then the QR code shows exactly that text
	# And the text names the session token, not an address
	fail_test("not implemented: step 4.1")


# Requirement: before the first phone, the lobby invites a phone to create it.
func test_before_the_first_phone_the_lobby_asks_to_be_created() -> void:
	# Given a table no phone has joined
	# When the lobby screen shows its summary
	# Then it says "Scan to create a lobby"
	# And every seat says "waiting for a phone"
	fail_test("not implemented: step 4.1")


# Requirement: a created private lobby shows its name and a lock, never the
# password.
func test_a_private_lobby_shows_its_name_and_a_lock_but_never_its_password() -> void:
	# Given the first phone created the private lobby "Friday Night" with the
	#   password "inkwell-42"
	# When the lobby screen shows the summary
	# Then it shows "Friday Night" and "Private"
	# And no text on the screen contains "inkwell-42"
	fail_test("not implemented: step 4.1")


# Requirement: the lobby shows who is seated and which Artist each chose.
func test_the_lobby_shows_who_is_seated_and_their_artists() -> void:
	# Given a public lobby where player 1's phone chose the Calligrapher and
	#   player 2's phone has joined without choosing
	# When the lobby screen shows the summary
	# Then it shows "Player 1 — Calligrapher" and "Player 2 — choosing an
	#   Artist"
	fail_test("not implemented: step 4.1")


# Requirement: a table that can't open for phones says so on the lobby.
func test_a_table_that_cannot_open_says_so() -> void:
	# Given the lobby screen
	# When it is told the table couldn't open ("the port is in use")
	# Then it shows "The table couldn't open for phones: the port is in use"
	fail_test("not implemented: step 4.1")


# Requirement: the coordinator's summary follows the lobby and holds no
# password or token, so nothing secret can reach the TV.
func test_the_summary_follows_the_lobby_and_holds_no_secret() -> void:
	# Given a table where the first phone creates the private lobby "Den" with
	#   the password "inkwell-42", a second phone joins and both choose Artists
	# When the summary is read after each step
	# Then its stage goes WAITING_FOR_CREATOR, CREATING, LOBBY, then PLAYING
	# And its seats and Artist choices match each step
	# And none of its values is the password, the session token or a seat token
	fail_test("not implemented: step 4.1")
