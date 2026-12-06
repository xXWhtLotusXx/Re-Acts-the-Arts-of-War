class_name LocalNetworkTableFinder
extends TableFinder

## The phone on the local Wi-Fi: finds its table by asking "who holds this
## code?" (see LocalNetworkFoundTableConnection). One of the only classes
## allowed to know about addresses and ports (vetting rule V23).

## Where a phone asks: everyone on its Wi-Fi.
const EVERYONE_ON_THE_WI_FI: String = "255.255.255.255"

var _factory: LocalNetworkConnectionFactory
var _question_address: String
var _question_port: int


## A phone uses the defaults; tests on one machine ask 127.0.0.1 on the test
## table's own discovery port.
func _init(factory: LocalNetworkConnectionFactory, question_address: String = EVERYONE_ON_THE_WI_FI, question_port: int = LocalNetworkTableHost.DISCOVERY_PORT) -> void:
	# Plain-English implementation:
	# 1. Keep the factory and where questions go.
	assert(false, "not implemented: step 3.2")


func connect_to(ticket: JoinTicket) -> PlayerConnection:
	# Plain-English implementation:
	# 1. Return the factory's connection searching for the ticket at the
	#    question address and port.
	assert(false, "not implemented: step 3.2")
	return null
