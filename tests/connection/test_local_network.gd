extends GutTest

## Requirements for the Wi-Fi connection, tested over the loopback address on
## this machine (step 3.2): the table binds to 127.0.0.1 with discovery port 0,
## so a test never collides with a running table. Waits count frames, never
## wall-clock sleeps, with a generous frame limit.


# Requirement: a phone finds the table from its code alone and the two can talk.
func test_a_phone_finds_the_table_by_its_code_and_messages_flow() -> void:
	# Given a LocalNetworkTableHost on 127.0.0.1 opened with the ticket ("4821",
	#   "session-token")
	# When a LocalNetworkTableFinder asking 127.0.0.1 on that table's discovery
	#   port connects to the typed code "4821" (no token)
	# Then within the frame limit both ends are open
	# And a JOIN sent by the phone before the table was found arrives at the
	#   table, and a JOIN_ACCEPTED sent back arrives at the phone, unchanged
	fail_test("not implemented: step 3.2")


# Requirement: a search for a code the table doesn't hold finds nothing, and a
# QR token that doesn't match isn't answered.
func test_a_wrong_code_or_token_finds_no_table() -> void:
	# Given the same table
	# When phones search for the code "1234", and for "4821" with the token
	#   "another-token"
	# Then both connections end up closed without ever opening
	fail_test("not implemented: step 3.2")


# Requirement: when two tables share a code, a QR token picks the right one, and
# a reply to a typed code never reveals the session token.
func test_the_qr_token_picks_between_two_tables_sharing_a_code() -> void:
	# Given two tables with the code "4821" and the tokens "token-a" and
	#   "token-b"
	# When a phone searches with ("4821", "token-b")
	# Then it connects to the second table
	# And a reply to a question asked without a token carries an empty token
	fail_test("not implemented: step 3.2")


# Requirement: the phone connects to the address the table's reply came from,
# never to one written in a reply, and a reply with the wrong token is ignored.
func test_the_phone_trusts_only_the_reply_source_and_token() -> void:
	# Given a phone searching with ("4821", "session-token"), and a fake
	#   "here" reply carrying the token "forged-token", sent first
	# When the real table's reply follows
	# Then the phone ignores the forged reply and connects to the real table
	fail_test("not implemented: step 3.2")


# Requirement: a device can't sweep the 10,000 codes quickly.
func test_questions_are_rate_limited_per_asker() -> void:
	# Given the table, and one asker sending 10 questions with the right code
	#   within the same second
	# Then it gets QUESTIONS_PER_SECOND_PER_ASKER replies, and no more until the
	#   next second
	fail_test("not implemented: step 3.2")
