extends GutTest

## Requirements for the Wi-Fi connection, tested over the loopback address on
## this machine (step 3.2): each table binds to 127.0.0.1 with discovery port 0,
## so a test never collides with a running table. Waits count polls (each one
## 16 simulated milliseconds, with a 2-millisecond real pause so the operating
## system can move the packets), never wall-clock sleeps.

const POLL_MILLISECONDS: int = 16
## Far more polls than any of these exchanges needs on loopback.
const MOST_POLLS: int = 600
const LOOPBACK: String = "127.0.0.1"

var _codec: MessageCodec = VariantMessageCodec.new()
var _discovery: LocalNetworkDiscoveryMessages = LocalNetworkDiscoveryTextMessages.new()
var _factory: LocalNetworkConnectionFactory = LocalNetworkWebSocketConnectionFactory.new(_codec, _discovery)
var _hosts: Array[LocalNetworkTableHost] = []


func after_each() -> void:
	# Plain-English implementation:
	# 1. Close every table the test opened, so its ports are free again.
	for host: LocalNetworkTableHost in _hosts:
		host.close()
	_hosts.clear()


# Requirement: a phone finds the table from its QR's session token and the two
# can talk.
func test_a_phone_finds_the_table_by_its_token_and_messages_flow() -> void:
	# Given a LocalNetworkTableHost on 127.0.0.1 opened with the session token
	#   "5e55a1"
	var host: LocalNetworkTableHost = _open_table("5e55a1")
	# When a LocalNetworkTableFinder asking 127.0.0.1 on that table's discovery
	#   port connects to the ticket "5e55a1"
	var phone: PlayerConnection = _finder_for(host).connect_to(JoinTicket.new("5e55a1"))
	var join: ProtocolMessage = ProtocolMessage.new(ProtocolMessage.Kind.JOIN, {"session_token": "5e55a1", "password": ""})
	phone.send(join)
	# Then within the poll limit both ends are open
	var table_ends: Array[PlayerConnection] = []
	_poll_until(func() -> bool:
		host.poll(POLL_MILLISECONDS)
		phone.poll(POLL_MILLISECONDS)
		table_ends.append_array(host.take_new_connections())
		return phone.is_open() and not table_ends.is_empty())
	assert_true(phone.is_open(), "The phone's connection should open.")
	assert_eq(table_ends.size(), 1, "The table should get exactly one connection.")
	if table_ends.is_empty():
		return
	var table_end: PlayerConnection = table_ends[0]
	# And a JOIN sent by the phone before the table was found arrives at the
	#   table, and a JOIN_ACCEPTED sent back arrives at the phone, unchanged
	var at_table: Array[ProtocolMessage] = []
	_poll_until(func() -> bool:
		table_end.poll(POLL_MILLISECONDS)
		at_table.append_array(table_end.take_messages())
		return not at_table.is_empty())
	assert_eq(at_table.map(func(message: ProtocolMessage) -> String: return var_to_str(message.to_dict())), [var_to_str(join.to_dict())],
			"The JOIN sent while searching should arrive, unchanged.")
	var accepted: ProtocolMessage = ProtocolMessage.new(ProtocolMessage.Kind.JOIN_ACCEPTED, {"seat": 1, "seat_token": "5ea71", "creates_lobby": false})
	table_end.send(accepted)
	var at_phone: Array[ProtocolMessage] = []
	_poll_until(func() -> bool:
		table_end.poll(POLL_MILLISECONDS)
		phone.poll(POLL_MILLISECONDS)
		at_phone.append_array(phone.take_messages())
		return not at_phone.is_empty())
	assert_eq(at_phone.map(func(message: ProtocolMessage) -> String: return var_to_str(message.to_dict())), [var_to_str(accepted.to_dict())],
			"The reply should arrive at the phone, unchanged.")
	phone.close()
	table_end.close()


# Requirement: a phone's lobby list shows the tables it can reach, as each table
# advertises itself, and never a password. (On one machine two tables can't
# share a discovery port, so each table is listed by its own search; on a real
# Wi-Fi every table answers the same broadcast.)
func test_the_lobby_list_shows_each_table_as_advertised() -> void:
	# Given a table waiting for a creator
	var waiting: LocalNetworkTableHost = _open_table("5e55a1")
	# When a finder searches for lobbies
	var finder: LocalNetworkTableFinder = _finder_for(waiting)
	finder.search_for_lobbies()
	var listed: Callable = func() -> bool:
		waiting.poll(POLL_MILLISECONDS)
		finder.poll(POLL_MILLISECONDS)
		return not finder.lobbies_found().is_empty()
	_poll_until(listed, 100)
	# Then it isn't listed: only a phone that scanned the TV's QR code may
	#   create the lobby (a stranger on the Wi-Fi can't take the table first)
	assert_eq(finder.lobbies_found().size(), 0, "A table waiting for a creator should not be listed.")
	# And once it advertises the private lobby "Friday Night" with one seat free,
	#   the list shows that
	waiting.advertise(LobbyListing.new("5e55a1", "Friday Night", LobbyListing.Visibility.PRIVATE, 1))
	_poll_until(func() -> bool:
		waiting.poll(POLL_MILLISECONDS)
		finder.poll(POLL_MILLISECONDS)
		return finder.lobbies_found().size() == 1 and finder.lobbies_found()[0].lobby_name == "Friday Night")
	assert_eq(_described(finder.lobbies_found()), [["5e55a1", "Friday Night", LobbyListing.Visibility.PRIVATE, 1]], "The list should show the lobby as advertised.")
	# And no listing can carry a password: a LobbyListing has no place for one
	var listing_fields: Array = LobbyListing.new("", "", LobbyListing.Visibility.PUBLIC, 0).get_property_list().map(func(property: Dictionary) -> String: return property["name"])
	assert_false(listing_fields.has("password"), "A listing has no password field to leak.")
	# And when the table closes, it drops off the list within
	#   FORGET_AFTER_MILLISECONDS
	waiting.close()
	for poll_number: int in range(LocalNetworkTableFinder.FORGET_AFTER_MILLISECONDS / POLL_MILLISECONDS + 10):
		finder.poll(POLL_MILLISECONDS)
	assert_eq(finder.lobbies_found().size(), 0, "A closed table should drop off the list.")


# Requirement: a search for a token no table holds finds nothing.
func test_an_unknown_token_finds_no_table() -> void:
	# Given the table "5e55a1"
	var host: LocalNetworkTableHost = _open_table("5e55a1")
	# When a phone connects to the ticket "5e55ff"
	var phone: PlayerConnection = _finder_for(host).connect_to(JoinTicket.new("5e55ff"))
	var ever_opened: Array[bool] = [false]
	_poll_until(func() -> bool:
		host.poll(POLL_MILLISECONDS)
		phone.poll(POLL_MILLISECONDS)
		ever_opened[0] = ever_opened[0] or phone.is_open()
		return phone.is_closed())
	# Then the connection ends up closed without ever opening
	assert_true(phone.is_closed(), "The search should give up.")
	assert_false(ever_opened[0], "It should never have opened.")
	assert_eq(host.take_new_connections().size(), 0, "The table should get no connection.")


# Requirement: after "New lobby" changes the table's ticket, the table answers
# only the new session token: an old QR code finds nothing (step 4.6).
func test_a_changed_ticket_answers_only_the_new_token() -> void:
	# Given the table "5e55a1", whose ticket is then changed to "5e55b2"
	var host: LocalNetworkTableHost = _open_table("5e55a1")
	host.change_ticket(JoinTicket.new("5e55b2"))
	# When one phone searches with the old token and another with the new one
	var stale: PlayerConnection = _finder_for(host).connect_to(JoinTicket.new("5e55a1"))
	var fresh: PlayerConnection = _finder_for(host).connect_to(JoinTicket.new("5e55b2"))
	var stale_ever_opened: Array[bool] = [false]
	_poll_until(func() -> bool:
		host.poll(POLL_MILLISECONDS)
		stale.poll(POLL_MILLISECONDS)
		fresh.poll(POLL_MILLISECONDS)
		stale_ever_opened[0] = stale_ever_opened[0] or stale.is_open()
		return stale.is_closed() and fresh.is_open())
	# Then the old token never connects, and the new one does
	assert_false(stale_ever_opened[0], "The old QR code should find nothing.")
	assert_true(stale.is_closed(), "The old QR code's search should give up.")
	assert_true(fresh.is_open(), "The new QR code should reach the table.")
	assert_eq(host.take_new_connections().size(), 1, "Only the new QR code's phone should connect.")
	fresh.close()


# Requirement: the phone takes only a reply for its own token, so another
# table, or a device answering for another session first, can't lead it
# astray. (Known limit of local play: a device on the same Wi-Fi answering
# with the right token is not told apart from the table, since the token is
# also in the lobby list; telling them apart needs the table's identity in the
# QR code and an encrypted connection, the same as reading the Wi-Fi traffic
# does. Recorded for the maintainer's decision.)
func test_the_phone_ignores_replies_for_other_sessions() -> void:
	# Given the real table "5e55a1", and a fake responder the phone asks instead:
	#   it answers first for the token "5e55ff" (pointing at a port nothing
	#   listens on), then passes the question on to the real table and relays its
	#   reply
	var host: LocalNetworkTableHost = _open_table("5e55a1")
	var responder: PacketPeerUDP = PacketPeerUDP.new()
	assert_eq(responder.bind(0, LOOPBACK), OK, "The fake responder should bind.")
	var finder: LocalNetworkTableFinder = LocalNetworkTableFinder.new(_factory, _discovery, LOOPBACK, responder.get_local_port())
	var phone: PlayerConnection = finder.connect_to(JoinTicket.new("5e55a1"))
	var phone_address: Array = []
	var table_ends: Array[PlayerConnection] = []
	# When the phone searches
	_poll_until(func() -> bool:
		phone.poll(POLL_MILLISECONDS)
		host.poll(POLL_MILLISECONDS)
		while responder.get_available_packet_count() > 0:
			var bytes: PackedByteArray = responder.get_packet()
			var sender: Array = [responder.get_packet_ip(), responder.get_packet_port()]
			if sender[1] == host.bound_discovery_port():
				responder.set_dest_address(phone_address[0], phone_address[1])
				responder.put_packet(bytes)
			elif phone_address.is_empty():
				phone_address.assign(sender)
				responder.set_dest_address(sender[0], sender[1])
				responder.put_packet(_discovery.reply(LobbyListing.new("5e55ff", "Forged", LobbyListing.Visibility.PUBLIC, 1), 1))
				responder.set_dest_address(LOOPBACK, host.bound_discovery_port())
				responder.put_packet(bytes)
		table_ends.append_array(host.take_new_connections())
		return phone.is_open() or phone.is_closed())
	# Then the phone ignores the forged reply and connects to the real table
	assert_true(phone.is_open(), "The phone should connect to the table holding its token.")
	assert_eq(table_ends.size(), 1, "The real table should get the connection.")
	responder.close()
	phone.close()
	for table_end: PlayerConnection in table_ends:
		table_end.close()


# Requirement: one device can't flood the table with questions.
func test_questions_are_rate_limited_per_asker() -> void:
	# Given the table with a lobby, and one asker sending 10 questions within the
	#   same second
	var host: LocalNetworkTableHost = _open_table("5e55a1")
	host.advertise(LobbyListing.new("5e55a1", "Open Table", LobbyListing.Visibility.PUBLIC, 1))
	var asker: PacketPeerUDP = PacketPeerUDP.new()
	asker.bind(0, LOOPBACK)
	asker.set_dest_address(LOOPBACK, host.bound_discovery_port())
	for question_number: int in range(10):
		asker.put_packet(_discovery.question_for_any_table())
	var replies: Array[int] = [0]
	var count_replies: Callable = func() -> bool:
		host.poll(1)
		while asker.get_available_packet_count() > 0:
			asker.get_packet()
			replies[0] += 1
		return false
	_poll_until(count_replies, 40)
	# Then it gets QUESTIONS_PER_SECOND_PER_ASKER replies, and no more until the
	#   next second
	assert_eq(replies[0], LocalNetworkTableHost.QUESTIONS_PER_SECOND_PER_ASKER, "Only so many questions a second should be answered.")
	host.poll(1000)
	asker.put_packet(_discovery.question_for_any_table())
	_poll_until(func() -> bool:
		count_replies.call()
		return replies[0] > LocalNetworkTableHost.QUESTIONS_PER_SECOND_PER_ASKER)
	assert_eq(replies[0], LocalNetworkTableHost.QUESTIONS_PER_SECOND_PER_ASKER + 1, "A new second should answer again.")
	asker.close()



# Requirement: a phone whose table is found but never completes the connection
# gives up, instead of hanging until the operating system's own timeout.
func test_a_connection_that_never_opens_gives_up() -> void:
	# Given a reply that points at a port nothing listens on (a table gone
	#   between its reply and the connection)
	var responder: PacketPeerUDP = PacketPeerUDP.new()
	assert_eq(responder.bind(0, LOOPBACK), OK, "The responder should bind.")
	var listener: TCPServer = TCPServer.new()
	assert_eq(listener.listen(0, LOOPBACK), OK, "A listener should start, to find a port and then close it.")
	var dead_port: int = listener.get_local_port()
	listener.stop()
	var finder: LocalNetworkTableFinder = LocalNetworkTableFinder.new(_factory, _discovery, LOOPBACK, responder.get_local_port())
	var phone: PlayerConnection = finder.connect_to(JoinTicket.new("5e55a1"))
	# When the phone searches, is answered, and tries to connect
	var replied: Array[bool] = [false]
	for poll_number: int in range(LocalNetworkConnection.OPEN_WITHIN_MILLISECONDS / POLL_MILLISECONDS + 100):
		phone.poll(POLL_MILLISECONDS)
		while responder.get_available_packet_count() > 0:
			responder.get_packet()
			if not replied[0]:
				replied[0] = true
				responder.set_dest_address(responder.get_packet_ip(), responder.get_packet_port())
				responder.put_packet(_discovery.reply(LobbyListing.new("5e55a1", "Gone", LobbyListing.Visibility.PUBLIC, 1), dead_port))
		if phone.is_closed():
			break
		OS.delay_msec(1)
	# Then it ends up closed, never open
	assert_true(replied[0], "The phone should have been answered.")
	assert_true(phone.is_closed(), "A connection that never opens should give up.")
	responder.close()


# Requirement: one device answering for many sessions can't fill a phone's
# lobby list: one address lists at most MOST_LISTINGS_PER_ADDRESS sessions
# (two, so a table answering from two network adapters is still listed once).
func test_one_address_lists_only_a_few_sessions() -> void:
	# Given a device answering a phone's search with 40 different sessions
	var responder: PacketPeerUDP = PacketPeerUDP.new()
	assert_eq(responder.bind(0, LOOPBACK), OK, "The responder should bind.")
	var finder: LocalNetworkTableFinder = LocalNetworkTableFinder.new(_factory, _discovery, LOOPBACK, responder.get_local_port())
	finder.search_for_lobbies()
	var answered: Array[bool] = [false]
	_poll_until(func() -> bool:
		finder.poll(POLL_MILLISECONDS)
		while responder.get_available_packet_count() > 0:
			responder.get_packet()
			responder.set_dest_address(responder.get_packet_ip(), responder.get_packet_port())
			for session_number: int in range(40):
				responder.put_packet(_discovery.reply(LobbyListing.new("5e55%02d" % session_number, "Fake %d" % session_number, LobbyListing.Visibility.PUBLIC, 1), 4000))
			answered[0] = true
		return answered[0] and finder.lobbies_found().size() > 0)
	for settle: int in range(20):
		finder.poll(POLL_MILLISECONDS)
		OS.delay_msec(1)
	# Then the list holds at most MOST_LISTINGS_PER_ADDRESS listings for it
	assert_eq(finder.lobbies_found().size(), LocalNetworkTableFinder.MOST_LISTINGS_PER_ADDRESS, "One address should list only a few sessions.")
	finder.stop_searching()
	responder.close()


# Requirement: a phone reads a table's reply only within the table's own limits,
# so a forged reply can't put an endless name or impossible seats in its list.
func test_replies_beyond_the_tables_limits_are_ignored() -> void:
	# Given replies with a 25-character name, 3 free seats, -1 free seats, and a
	#   port of 0, and a reply within every limit
	var too_long: LobbyListing = LobbyListing.new("5e55a1", "x".repeat(LobbyListing.LONGEST_LOBBY_NAME + 1), LobbyListing.Visibility.PUBLIC, 1)
	var too_many_seats: LobbyListing = LobbyListing.new("5e55a1", "Open Table", LobbyListing.Visibility.PUBLIC, LobbyListing.MOST_SEATS_FREE + 1)
	var negative_seats: LobbyListing = LobbyListing.new("5e55a1", "Open Table", LobbyListing.Visibility.PUBLIC, -1)
	var good: LobbyListing = LobbyListing.new("5e55a1", "x".repeat(LobbyListing.LONGEST_LOBBY_NAME), LobbyListing.Visibility.PRIVATE, 2)
	# When the phone reads each
	# Then only the reply within every limit is read
	assert_null(_discovery.read_reply(_discovery.reply(too_long, 4000)), "A name longer than a table allows should be refused.")
	assert_null(_discovery.read_reply(_discovery.reply(too_many_seats, 4000)), "More free seats than a table has should be refused.")
	assert_null(_discovery.read_reply(_discovery.reply(negative_seats, 4000)), "Negative free seats should be refused.")
	var invisible: LobbyListing = LobbyListing.new("5e55a1", "Open" + String.chr(0x200B) + "Table", LobbyListing.Visibility.PUBLIC, 1)
	assert_null(_discovery.read_reply(_discovery.reply(invisible, 4000)), "A name with invisible characters should be refused.")
	assert_null(_discovery.read_reply(_discovery.reply(good, 0)), "Port 0 should be refused.")
	var read: LocalNetworkDiscoveryReply = _discovery.read_reply(_discovery.reply(good, 4000))
	assert_not_null(read, "A reply within every limit should be read.")
	if read != null:
		assert_eq([read.listing.session_token, read.listing.lobby_name, read.listing.visibility, read.listing.seats_free, read.port],
				["5e55a1", good.lobby_name, LobbyListing.Visibility.PRIVATE, 2, 4000], "Its fields should read back unchanged.")


# Requirement: a phone still finds its table when the Wi-Fi loses and repeats
# discovery packets.
func test_the_phone_finds_its_table_through_a_lossy_network() -> void:
	# Given the table, and a relay between it and the phone that drops every
	#   other question and sends every reply twice
	var host: LocalNetworkTableHost = _open_table("5e55a1")
	var relay: PacketPeerUDP = PacketPeerUDP.new()
	assert_eq(relay.bind(0, LOOPBACK), OK, "The relay should bind.")
	var finder: LocalNetworkTableFinder = LocalNetworkTableFinder.new(_factory, _discovery, LOOPBACK, relay.get_local_port())
	var phone: PlayerConnection = finder.connect_to(JoinTicket.new("5e55a1"))
	var phone_address: Array = []
	var questions_seen: Array[int] = [0]
	var table_ends: Array[PlayerConnection] = []
	# When the phone searches through it
	_poll_until(func() -> bool:
		phone.poll(POLL_MILLISECONDS)
		host.poll(POLL_MILLISECONDS)
		while relay.get_available_packet_count() > 0:
			var bytes: PackedByteArray = relay.get_packet()
			var sender_port: int = relay.get_packet_port()
			if sender_port == host.bound_discovery_port():
				relay.set_dest_address(phone_address[0], phone_address[1])
				relay.put_packet(bytes)
				relay.put_packet(bytes)
			else:
				phone_address.assign([relay.get_packet_ip(), sender_port])
				questions_seen[0] += 1
				if questions_seen[0] % 2 == 1:
					continue
				relay.set_dest_address(LOOPBACK, host.bound_discovery_port())
				relay.put_packet(bytes)
		table_ends.append_array(host.take_new_connections())
		return phone.is_open() or phone.is_closed())
	# Then it connects, once, within its search time
	assert_true(phone.is_open(), "The phone should still find and reach its table.")
	assert_eq(table_ends.size(), 1, "A repeated reply should make only one connection.")
	assert_gt(questions_seen[0], 1, "The phone should have asked again after the lost question.")
	relay.close()
	phone.close()
	for table_end: PlayerConnection in table_ends:
		table_end.close()

# --- Helpers ---

## A table on 127.0.0.1 with discovery port 0, opened with `session_token`.
func _open_table(session_token: String) -> LocalNetworkTableHost:
	# Plain-English implementation:
	# 1. Make the host bound to the loopback address on any free discovery port,
	#    open it with the token (asserting it opened), and remember it for
	#    closing after the test.
	var host: LocalNetworkTableHost = LocalNetworkTableHost.new(_factory, _discovery, 0, LOOPBACK)
	assert_eq(host.open(JoinTicket.new(session_token)), OK, "The test table should open.")
	_hosts.append(host)
	return host


## A finder asking `host` on the loopback address.
func _finder_for(host: LocalNetworkTableHost) -> LocalNetworkTableFinder:
	# Plain-English implementation:
	# 1. Return a finder asking 127.0.0.1 on the host's discovery port.
	return LocalNetworkTableFinder.new(_factory, _discovery, LOOPBACK, host.bound_discovery_port())


## Calls `step` until it returns true or `most_polls` have passed, pausing 2
## real milliseconds between calls so the operating system can move packets.
func _poll_until(step: Callable, most_polls: int = MOST_POLLS) -> void:
	# Plain-English implementation:
	# 1. Up to most_polls times: call the step, stop if it returned true, else
	#    pause 2 milliseconds.
	for poll_number: int in range(most_polls):
		if step.call():
			return
		OS.delay_msec(2)


## Each listing as [token, name, visibility, free seats].
func _described(listings: Array[LobbyListing]) -> Array:
	# Plain-English implementation:
	# 1. Return each listing's token, name, visibility and free seats, in order.
	return listings.map(func(listing: LobbyListing) -> Array: return [listing.session_token, listing.lobby_name, listing.visibility, listing.seats_free])
