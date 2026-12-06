extends GutTest

## Requirements for joining a table by QR code or typed code (step 3.2).


# Requirement: the QR text names the session, never an address, so the same QR
# works for local and internet play (vetting rule V23).
func test_the_qr_text_holds_the_code_and_token_and_reads_back() -> void:
	# Given the ticket ("4821", "session-token")
	# When the QrCodeJoin makes its QR text
	# Then the text is "react-arts-of-war:join?code=4821&token=session-token"
	# And reading that text back gives the same code and token
	fail_test("not implemented: step 3.2")


# Requirement: only our own QR texts and exactly 4 typed digits make a ticket.
func test_foreign_qr_texts_and_bad_codes_make_no_ticket() -> void:
	# Given QR texts from elsewhere ("https://example.com"), with the code or
	#   token missing or repeated, or a 3- or 5-digit code; and typed codes
	#   "482", "48210", "48a1" and ""
	# When each is read
	# Then none makes a ticket
	# But the typed code " 0421 " makes the ticket ("0421", "") (spaces ignored,
	#   the leading zero kept)
	fail_test("not implemented: step 3.2")


# Requirement: the codes and tokens a table makes are well formed and
# unguessable.
func test_random_secrets_are_well_formed_and_differ() -> void:
	# Given the RandomSessionSecrets
	# When it makes 50 tickets and 50 seat tokens
	# Then every code is exactly 4 digits, every token is 32 hexadecimal
	#   characters (128 bits), and no two tokens are equal
	fail_test("not implemented: step 3.2")
