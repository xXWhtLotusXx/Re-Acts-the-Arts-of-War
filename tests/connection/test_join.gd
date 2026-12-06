extends GutTest

## Requirements for joining a table by its QR code or from the lobby list
## (step 3.2).


# Requirement: the QR text names the session, never an address, so the same QR
# works for local and internet play (vetting rule V23).
func test_the_qr_text_holds_the_session_token_and_reads_back() -> void:
	# Given the ticket with session token "5e55a1"
	# When the QrCodeJoin makes its QR text
	# Then the text is "react-arts-of-war:join?token=5e55a1"
	# And reading that text back gives the same session token
	fail_test("not implemented: step 3.2")


# Requirement: only our own QR texts make a ticket.
func test_foreign_qr_texts_make_no_ticket() -> void:
	# Given QR texts from elsewhere ("https://example.com",
	#   "react-arts-of-war:other?token=5e55"), with the token missing, empty,
	#   repeated, or not lowercase hexadecimal ("5E55", "5e 55")
	# When each is read
	# Then none makes a ticket
	fail_test("not implemented: step 3.2")


# Requirement: a lobby picked from the list joins the same session as its QR.
func test_a_listed_lobby_gives_the_ticket_of_its_session() -> void:
	# Given a lobby listing with session token "5e55b2"
	# When the QrCodeJoin makes its ticket
	# Then the ticket's session token is "5e55b2", the same as scanning that
	#   table's QR would give
	fail_test("not implemented: step 3.2")


# Requirement: the tokens a table makes are well formed and unguessable.
func test_random_secrets_are_well_formed_and_differ() -> void:
	# Given the RandomSessionSecrets
	# When it makes 50 tickets and 50 seat tokens
	# Then every token is 32 lowercase hexadecimal characters (128 bits), and no
	#   two are equal
	fail_test("not implemented: step 3.2")
