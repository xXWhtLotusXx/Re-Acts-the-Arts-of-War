extends GutTest

## Requirements for the Wi-Fi connection, tested over the loopback address on
## this machine (step 3.2): each table binds to 127.0.0.1 with discovery port 0,
## so a test never collides with a running table. Waits count frames, never
## wall-clock sleeps, with a generous frame limit.


# Requirement: a phone finds the table from its QR's session token and the two
# can talk.
func test_a_phone_finds_the_table_by_its_token_and_messages_flow() -> void:
	# Given a LocalNetworkTableHost on 127.0.0.1 opened with the session token
	#   "5e55a1"
	# When a LocalNetworkTableFinder asking 127.0.0.1 on that table's discovery
	#   port connects to the ticket "5e55a1"
	# Then within the frame limit both ends are open
	# And a JOIN sent by the phone before the table was found arrives at the
	#   table, and a JOIN_ACCEPTED sent back arrives at the phone, unchanged
	fail_test("not implemented: step 3.2")


# Requirement: a phone's lobby list shows each table it can reach, as the table
# advertises it, and never a password.
func test_the_lobby_list_shows_each_table_as_advertised() -> void:
	# Given two tables: one waiting for a creator, one advertising the private
	#   lobby "Friday Night" with one seat free
	# When a finder searches for lobbies
	# Then within the frame limit it lists both, each once: one WAITING_FOR_
	#   CREATOR, and "Friday Night", PRIVATE, 1 seat free
	# And no reply it received contains the private lobby's password
	# And when the second table closes, it drops off the list within
	#   FORGET_AFTER_MILLISECONDS
	fail_test("not implemented: step 3.2")


# Requirement: a search for a token no table holds finds nothing.
func test_an_unknown_token_finds_no_table() -> void:
	# Given the table "5e55a1"
	# When a phone connects to the ticket "5e55ff"
	# Then the connection ends up closed without ever opening
	fail_test("not implemented: step 3.2")


# Requirement: the phone connects to the address the table's reply came from,
# never to one written in a reply, and a reply for another token is ignored.
func test_the_phone_trusts_only_the_reply_source_and_token() -> void:
	# Given a phone searching for "5e55a1", and a fake "here" reply for the
	#   token "5e55ff", sent first
	# When the real table's reply follows
	# Then the phone ignores the fake reply and connects to the real table
	fail_test("not implemented: step 3.2")


# Requirement: one device can't flood the table with questions.
func test_questions_are_rate_limited_per_asker() -> void:
	# Given the table, and one asker sending 10 questions within the same second
	# Then it gets QUESTIONS_PER_SECOND_PER_ASKER replies, and no more until the
	#   next second
	fail_test("not implemented: step 3.2")
