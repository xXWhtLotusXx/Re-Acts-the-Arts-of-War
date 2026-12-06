extends GutTest

## Guard for vetting rule V23: the local network is one way of connecting among
## others to come (internet play), so nothing outside the local-network classes
## may know about addresses, ports, sockets or the Wi-Fi. The composition roots
## build those classes with their own defaults, so they need no address or port
## either.


# Requirement: only connection/local_network_*.gd mention IP addresses, ports,
# sockets or networking classes.
func test_network_details_stay_in_the_local_network_classes() -> void:
	# Given every script in the project outside the add-ons, the tests and
	#   connection/local_network_*.gd (comments and quoted text left out for the
	#   names; quoted text kept for literal addresses)
	# When each is searched for networking: the classes WebSocketPeer,
	#   WebSocketMultiplayerPeer, TCPServer, StreamPeerTCP, StreamPeerTLS,
	#   PacketPeerUDP, PacketPeerDTLS, UDPServer, DTLSServer, HTTPRequest,
	#   HTTPClient, IP, UPNP, any ENet... or WebRTC... class, and any
	#   ...MultiplayerPeer; the word "port" as a name; and anything shaped like
	#   an IPv4 address in quotes
	# Then nothing is found, and each finding names the file and line
	# And the scan did reach connection/ and players/
	# And it is break-checked once: a planted "var port: int" in
	#   connection/match_coordinator.gd is found, then restored
	fail_test("not implemented: step 3.2")
