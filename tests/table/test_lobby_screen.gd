extends GutTest

## Requirements for the table's lobby screen (step 4.1).

const PASSWORD: String = "inkwell-42"

var _discovery: LocalNetworkDiscoveryMessages = LocalNetworkDiscoveryTextMessages.new()
var _join: JoinMethod = QrCodeJoin.new(LocalNetworkTableFinder.new(LocalNetworkWebSocketConnectionFactory.new(VariantMessageCodec.new(), _discovery), _discovery))
var _catalog: CardCatalog = ResourceCardCatalog.new(TableWithPhones.ARTISTS)


func _new_screen() -> TableLobbyScreen:
	# Plain-English implementation:
	# 1. Make a lobby screen naming each Artist as the card data does, add it
	#    to the tree (freed after the test) and return it.
	var names: Dictionary[StringName, String] = {}
	for artist_id: StringName in TableWithPhones.ARTISTS:
		names[artist_id] = _catalog.artist(artist_id).name
	var screen: TableLobbyScreen = TableLobbyScreen.new(names)
	add_child_autofree(screen)
	return screen


func _show(screen: TableLobbyScreen, table: TableWithPhones) -> void:
	# Plain-English implementation:
	# 1. Show the screen the coordinator's summary and the join method's QR
	#    text for its ticket, as the composition root does.
	screen.show_lobby(table.coordinator.lobby_summary(), _join.qr_text_for(table.coordinator.ticket()))


# Requirement: the lobby shows the QR text it gets from the JoinMethod and
# never builds it itself (vetting rule V23).
func test_the_lobby_shows_the_qr_text_the_join_method_makes() -> void:
	# Given a table opened over in-memory phones, and the QR code join method
	var table: TableWithPhones = TableWithPhones.new()
	var session_token: String = table.open()
	var screen: TableLobbyScreen = _new_screen()
	# When the lobby screen is shown the coordinator's summary and the join
	#   method's QR text for the coordinator's ticket
	_show(screen, table)
	# Then the QR code shows exactly that text
	assert_eq(screen.qr_text_shown(), _join.qr_text_for(table.coordinator.ticket()), "The QR code should show the join method's text.")
	# And the text names the session token, and the join method reads it back
	assert_string_contains(screen.qr_text_shown(), session_token, "The QR text should name the session.")
	assert_eq(_join.ticket_from_qr_text(screen.qr_text_shown()).session_token, session_token, "A phone scanning the QR should find this table's session.")
	# And the drawn code is big enough to hold the whole text: over 32 bytes
	#   need at least version 3 (29 modules) at medium error correction
	assert_gt(screen.qr_text_shown().to_utf8_buffer().size(), 32, "The join text should be long enough for this check to mean something.")
	assert_gte(screen.qr_modules_across(), 29, "The QR code should be drawn from the whole text, not left empty.")


# Requirement: before the first phone, the lobby invites a phone to create it.
func test_before_the_first_phone_the_lobby_asks_to_be_created() -> void:
	# Given a table no phone has joined
	var table: TableWithPhones = TableWithPhones.new()
	table.open()
	var screen: TableLobbyScreen = _new_screen()
	# When the lobby screen shows its summary
	_show(screen, table)
	# Then it says "Scan to create a lobby"
	assert_string_contains(screen.text_shown(), "Scan to create a lobby", "The lobby should invite the first phone to create it.")
	# And every seat says "waiting for a phone"
	assert_string_contains(screen.text_shown(), "Player 1 — waiting for a phone", "Seat 1 should be waiting for a phone.")
	assert_string_contains(screen.text_shown(), "Player 2 — waiting for a phone", "Seat 2 should be waiting for a phone.")
	# And it doesn't call itself public or private before anyone has chosen
	assert_false(screen.text_shown().contains("Public") or screen.text_shown().contains("Private"), "No visibility should be shown before the lobby exists.")


# Requirement: a created private lobby shows its name and a lock, never the
# password.
func test_a_private_lobby_shows_its_name_and_a_lock_but_never_its_password() -> void:
	# Given the first phone created the private lobby "Friday Night" with the
	#   password "inkwell-42"
	var table: TableWithPhones = TableWithPhones.new()
	table.open()
	var creator: InMemoryConnection = table.join()
	table.send(creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Friday Night", "visibility": LobbyListing.Visibility.PRIVATE, "password": PASSWORD})
	table.tick()
	var screen: TableLobbyScreen = _new_screen()
	# When the lobby screen shows the summary
	_show(screen, table)
	# Then it shows "Friday Night" and "Private"
	assert_string_contains(screen.text_shown(), "Friday Night", "The lobby's name should be shown.")
	assert_string_contains(screen.text_shown(), "Private", "A private lobby should say so.")
	# And no text on the screen, nor the QR code, contains "inkwell-42"
	assert_false(screen.text_shown().contains(PASSWORD), "The password should never be on the TV.")
	assert_false(screen.qr_text_shown().contains(PASSWORD), "The password should never be in the QR code.")


# Requirement: the lobby shows who is seated and which Artist each chose.
func test_the_lobby_shows_who_is_seated_and_their_artists() -> void:
	# Given a public lobby where player 1's phone chose the Calligrapher and
	#   player 2's phone has joined without choosing
	var table: TableWithPhones = TableWithPhones.new()
	table.open()
	var creator: InMemoryConnection = table.join()
	table.send(creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Den", "visibility": LobbyListing.Visibility.PUBLIC, "password": ""})
	table.tick()
	table.join()
	table.send(creator, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"calligrapher"})
	table.tick()
	var screen: TableLobbyScreen = _new_screen()
	# When the lobby screen shows the summary
	_show(screen, table)
	# Then it shows "Player 1 — The Calligrapher" and "Player 2 — choosing an
	#   Artist", and "Public"
	assert_string_contains(screen.text_shown(), "Player 1 — The Calligrapher", "Seat 1 should show its Artist.")
	assert_string_contains(screen.text_shown(), "Player 2 — choosing an Artist", "Seat 2 should be choosing.")
	assert_string_contains(screen.text_shown(), "Public", "A public lobby should say so.")
	# And no seat is shown as waiting for a phone
	assert_false(screen.text_shown().contains("waiting for a phone"), "Both seats are taken.")


# Requirement: a table that can't open for phones says so on the lobby.
func test_a_table_that_cannot_open_says_so() -> void:
	# Given the lobby screen
	var screen: TableLobbyScreen = _new_screen()
	# When it is told the table couldn't open ("the port is in use")
	screen.show_open_failure("the port is in use")
	# Then it shows "The table couldn't open for phones: the port is in use"
	assert_string_contains(screen.text_shown(), "The table couldn't open for phones: the port is in use", "The failure should be shown.")
	# And it stays when the lobby is drawn again, as it is every frame
	var table: TableWithPhones = TableWithPhones.new()
	table.open()
	_show(screen, table)
	assert_string_contains(screen.text_shown(), "The table couldn't open for phones", "The failure should stay on screen.")


# Requirement: the coordinator's summary follows the lobby and holds no
# password or token, so nothing secret can reach the TV.
func test_the_summary_follows_the_lobby_and_holds_no_secret() -> void:
	# Given a table where the first phone creates the private lobby "Den" with
	#   the password "inkwell-42", a second phone joins and both choose Artists
	var table: TableWithPhones = TableWithPhones.new()
	var session_token: String = table.open()
	var summaries: Array[LobbySummary] = [table.coordinator.lobby_summary()]
	var creator: InMemoryConnection = table.join()
	summaries.append(table.coordinator.lobby_summary())
	table.send(creator, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Den", "visibility": LobbyListing.Visibility.PRIVATE, "password": PASSWORD})
	table.tick()
	var second: InMemoryConnection = table.join(PASSWORD)
	summaries.append(table.coordinator.lobby_summary())
	table.send(creator, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"calligrapher"})
	table.send(second, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"dancer"})
	table.tick()
	summaries.append(table.coordinator.lobby_summary())
	# When the summary is read after each step
	# Then its stage goes WAITING_FOR_CREATOR, CREATING, LOBBY, then PLAYING
	var stages: Array = summaries.map(func(summary: LobbySummary) -> MatchCoordinator.Stage: return summary.stage)
	assert_eq(stages, [MatchCoordinator.Stage.WAITING_FOR_CREATOR, MatchCoordinator.Stage.CREATING, MatchCoordinator.Stage.LOBBY, MatchCoordinator.Stage.PLAYING], "The summary should follow the stages.")
	# And its seats and Artist choices match each step
	assert_eq(summaries[0].seated_players, [] as Array[int], "No one is seated before the first phone.")
	assert_eq(summaries[1].seated_players, [0] as Array[int], "The creator takes seat 0.")
	assert_eq(summaries[2].seated_players, [0, 1] as Array[int], "The second phone takes seat 1.")
	assert_eq(summaries[2].lobby_name, "Den", "The lobby's name should be in the summary.")
	assert_eq(summaries[2].visibility, LobbyListing.Visibility.PRIVATE, "The summary should say the lobby is private.")
	assert_eq(summaries[3].artist_choices, {0: &"calligrapher", 1: &"dancer"} as Dictionary[int, StringName], "Both choices should be in the summary.")
	# And none of its values is the password, the session token or a seat token
	var secrets: Array[String] = [PASSWORD, session_token, table.seat_token_of(creator), table.seat_token_of(second)]
	for summary: LobbySummary in summaries:
		var everything: String = var_to_str([summary.stage, summary.lobby_name, summary.visibility, summary.seated_players, summary.artist_choices])
		for secret: String in secrets:
			assert_false(everything.contains(secret), "The summary should never hold %s." % secret)
