extends GutTest

## Requirements for joining a table by its QR code or from the lobby list
## (step 3.2).

var _discovery: LocalNetworkDiscoveryMessages = LocalNetworkDiscoveryTextMessages.new()
var _join: JoinMethod = QrCodeJoin.new(LocalNetworkTableFinder.new(LocalNetworkWebSocketConnectionFactory.new(VariantMessageCodec.new(), _discovery), _discovery))


# Requirement: the QR text names the session, never an address, so the same QR
# works for local and internet play (vetting rule V23).
func test_the_qr_text_holds_the_session_token_and_reads_back() -> void:
	# Given the ticket with session token "5e55a1"
	var ticket: JoinTicket = JoinTicket.new("5e55a1")
	# When the QrCodeJoin makes its QR text
	var text: String = _join.qr_text_for(ticket)
	# Then the text is "react-arts-of-war:join?token=5e55a1"
	assert_eq(text, "react-arts-of-war:join?token=5e55a1", "The QR text should hold only the session token.")
	# And reading that text back gives the same session token
	var read_back: JoinTicket = _join.ticket_from_qr_text(text)
	assert_not_null(read_back, "Our own QR text should read back.")
	assert_eq(read_back.session_token if read_back != null else "", "5e55a1", "It should give the same session token.")


# Requirement: only our own QR texts make a ticket.
func test_foreign_qr_texts_make_no_ticket() -> void:
	# Given QR texts from elsewhere ("https://example.com",
	#   "react-arts-of-war:other?token=5e55"), with the token missing, empty,
	#   repeated, or not lowercase hexadecimal ("5E55", "5e 55")
	var foreign: Array[String] = [
		"https://example.com",
		"react-arts-of-war:other?token=5e55",
		"react-arts-of-war:join?",
		"react-arts-of-war:join?token=",
		"react-arts-of-war:join?token=5e55&token=5e55",
		"react-arts-of-war:join?token=5E55",
		"react-arts-of-war:join?token=5e 55",
		"react-arts-of-war:join?code=4821",
	]
	# When each is read
	# Then none makes a ticket
	for text: String in foreign:
		assert_null(_join.ticket_from_qr_text(text), "\"%s\" should make no ticket." % text)


# Requirement: a lobby picked from the list joins the same session as its QR.
func test_a_listed_lobby_gives_the_ticket_of_its_session() -> void:
	# Given a lobby listing with session token "5e55b2"
	var listing: LobbyListing = LobbyListing.new("5e55b2", "Friday Night", LobbyListing.Visibility.PRIVATE, 1)
	# When the QrCodeJoin makes its ticket
	var ticket: JoinTicket = _join.ticket_for(listing)
	# Then the ticket's session token is "5e55b2", the same as scanning that
	#   table's QR would give
	assert_eq(ticket.session_token, "5e55b2", "A listed lobby should join its own session.")
	assert_eq(_join.ticket_from_qr_text(_join.qr_text_for(ticket)).session_token, "5e55b2", "Its QR would name the same session.")


# Requirement: the tokens a table makes are well formed and unguessable.
func test_random_secrets_are_well_formed_and_differ() -> void:
	# Given the RandomSessionSecrets
	var secrets: SessionSecrets = RandomSessionSecrets.new()
	# When it makes 50 tickets and 50 seat tokens
	var tokens: Dictionary[String, bool] = {}
	for token_number: int in range(50):
		tokens[secrets.new_ticket().session_token] = true
		tokens[secrets.new_seat_token()] = true
	# Then every token is 32 lowercase hexadecimal characters (128 bits), and no
	#   two are equal
	assert_eq(tokens.size(), 100, "No two tokens should be equal.")
	for token: String in tokens:
		assert_eq(token.length(), 32, "Each token should be 128 bits.")
		assert_true(_join.ticket_from_qr_text("react-arts-of-war:join?token=" + token) != null, "Each token should be lowercase hexadecimal.")
