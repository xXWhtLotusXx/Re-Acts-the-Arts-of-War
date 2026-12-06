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
var _question_address: String
var _question_port: int
var _asking: PacketPeerUDP
var _searching: bool = false
var _listings: Array[LobbyListing] = []
var _listing_ages: Array[int] = []


## A phone uses the defaults; tests on one machine ask 127.0.0.1 on the test
## table's own discovery port.
func _init(factory: LocalNetworkConnectionFactory, question_address: String = EVERYONE_ON_THE_WI_FI, question_port: int = LocalNetworkTableHost.DISCOVERY_PORT) -> void:
	# Plain-English implementation:
	# 1. Keep the factory and where questions go.
	assert(false, "not implemented: step 3.2")


func search_for_lobbies() -> void:
	# Plain-English implementation:
	# 1. Open the asking UDP socket with broadcasting enabled (if not already),
	#    forget the old list, and start asking at once.
	assert(false, "not implemented: step 3.2")


func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. While searching, every LIST_ASK_EVERY_MILLISECONDS send
	#    "react-arts-of-war:who?" to the question address and port.
	# 2. Read each "here" reply (see LocalNetworkTableHost.poll); a reply that
	#    doesn't parse is ignored. Update the listing with that session token, or
	#    add it, and reset its age.
	# 3. Age every listing; forget those older than FORGET_AFTER_MILLISECONDS
	#    (the table closed or filled up and stopped answering).
	assert(false, "not implemented: step 3.2")


func lobbies_found() -> Array[LobbyListing]:
	# Plain-English implementation:
	# 1. Return the current listings, in the order found.
	assert(false, "not implemented: step 3.2")
	return []


func connect_to(ticket: JoinTicket) -> PlayerConnection:
	# Plain-English implementation:
	# 1. Return the factory's connection searching for the ticket at the
	#    question address and port.
	assert(false, "not implemented: step 3.2")
	return null
