class_name LocalNetworkTableFinder
extends TableFinder

## The phone on the local Wi-Fi: lists the tables that answer "which tables are
## here?", and finds a particular table by its session token (see
## LocalNetworkFoundTableConnection). One of the only classes allowed to know
## about addresses and ports (vetting rule V23).

## Where a phone asks: everyone on its Wi-Fi.
const EVERYONE_ON_THE_WI_FI: String = "255.255.255.255"
## How often to ask while listing, and how long a table that stops answering
## stays listed.
const LIST_ASK_EVERY_MILLISECONDS: int = 1000
const FORGET_AFTER_MILLISECONDS: int = 4000

var _factory: LocalNetworkConnectionFactory
var _discovery: LocalNetworkDiscoveryMessages
var _question_address: String
var _question_port: int
var _asking: PacketPeerUDP
var _searching: bool = false
var _since_asked_milliseconds: int = 0
var _listings: Array[LobbyListing] = []
var _listing_ages: Array[int] = []


## A phone uses the defaults; tests on one machine ask 127.0.0.1 on the test
## table's own discovery port.
func _init(factory: LocalNetworkConnectionFactory, discovery: LocalNetworkDiscoveryMessages, question_address: String = EVERYONE_ON_THE_WI_FI, question_port: int = LocalNetworkTableHost.DISCOVERY_PORT) -> void:
	# Plain-English implementation:
	# 1. Keep the factory, the discovery messages and where questions go.
	_factory = factory
	_discovery = discovery
	_question_address = question_address
	_question_port = question_port


func search_for_lobbies() -> void:
	# Plain-English implementation:
	# 1. Open the asking UDP socket with broadcasting enabled (if not already),
	#    forget the old list, and start asking at once.
	if _asking == null:
		_asking = PacketPeerUDP.new()
		_asking.set_broadcast_enabled(true)
		_asking.bind(0)
	_listings.clear()
	_listing_ages.clear()
	_searching = true
	_since_asked_milliseconds = LIST_ASK_EVERY_MILLISECONDS


func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. While searching, every LIST_ASK_EVERY_MILLISECONDS ask the question for
	#    any table at the question address and port.
	# 2. Read each reply (anything that doesn't read as one is ignored). Replace
	#    the listing with that session token, or add it, and reset its age.
	# 3. Age every listing; forget those older than FORGET_AFTER_MILLISECONDS
	#    (the table closed and stopped answering).
	if not _searching:
		return
	_since_asked_milliseconds += elapsed_milliseconds
	if _since_asked_milliseconds >= LIST_ASK_EVERY_MILLISECONDS:
		_since_asked_milliseconds = 0
		_asking.set_dest_address(_question_address, _question_port)
		_asking.put_packet(_discovery.question_for_any_table())
	for index: int in range(_listing_ages.size()):
		_listing_ages[index] += elapsed_milliseconds
	while _asking.get_available_packet_count() > 0:
		var answer: Dictionary = _discovery.read_reply(_asking.get_packet())
		if answer.is_empty():
			continue
		var listing: LobbyListing = answer["listing"]
		var found_at: int = _listings.find_custom(func(known: LobbyListing) -> bool: return known.session_token == listing.session_token)
		if found_at == -1:
			_listings.append(listing)
			_listing_ages.append(0)
		else:
			_listings[found_at] = listing
			_listing_ages[found_at] = 0
	var kept_listings: Array[LobbyListing] = []
	var kept_ages: Array[int] = []
	for index: int in range(_listings.size()):
		if _listing_ages[index] <= FORGET_AFTER_MILLISECONDS:
			kept_listings.append(_listings[index])
			kept_ages.append(_listing_ages[index])
	_listings = kept_listings
	_listing_ages = kept_ages


func lobbies_found() -> Array[LobbyListing]:
	# Plain-English implementation:
	# 1. Return the current listings, in the order found.
	return _listings.duplicate()


func connect_to(ticket: JoinTicket) -> PlayerConnection:
	# Plain-English implementation:
	# 1. Return the factory's connection searching for the ticket at the
	#    question address and port.
	return _factory.connection_searching_for(ticket, _question_address, _question_port)
