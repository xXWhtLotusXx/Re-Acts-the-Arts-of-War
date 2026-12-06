extends GutTest

## Guard for vetting rule V23: the local network is one way of connecting among
## others to come (internet play), so nothing outside the local-network classes
## may know about addresses, ports, sockets or the Wi-Fi. The composition roots
## build those classes with their own defaults, so they need no address or port
## either.

const SKIPPED_FOLDERS: Array[String] = ["res://addons/", "res://tests/", "res://.godot/", "res://android/", "res://build/"]
const LOCAL_NETWORK_SCRIPT_PREFIX: String = "res://connection/local_network_"
const NETWORK_NAMES: String = r"\b(WebSocketPeer|WebSocketMultiplayerPeer|TCPServer|StreamPeerTCP|StreamPeerTLS|PacketPeerUDP|PacketPeerDTLS|UDPServer|DTLSServer|HTTPRequest|HTTPClient|IP|UPNP|ENet\w*|WebRTC\w*|\w*MultiplayerPeer)\b|(?<![A-Za-z0-9])(\w*_)?port(_\w*)?\b"
const QUOTED_IPV4_ADDRESS: String = r"""["'][0-9]{1,3}(\.[0-9]{1,3}){3}["']"""

var _scanner: SourceScanner = SourceScanner.new()


# Requirement: only connection/local_network_*.gd mention IP addresses, ports,
# sockets or networking classes.
func test_network_details_stay_in_the_local_network_classes() -> void:
	# Given every script in the project outside the add-ons, the tests and
	#   connection/local_network_*.gd
	var scanned: Array[String] = []
	for path: String in _scanner.scripts_under("res://", SKIPPED_FOLDERS):
		if not path.begins_with(LOCAL_NETWORK_SCRIPT_PREFIX):
			scanned.append(path)
	# And the scan did reach connection/ and players/
	assert_true(scanned.has("res://connection/match_coordinator.gd"), "The scan should reach connection/.")
	assert_true(scanned.has("res://players/player_controller.gd"), "The scan should reach players/.")
	# When each is searched for networking: the networking classes, "port" as a
	#   name or part of one ("table_port", "_port"; comments and quoted text left
	#   out), and anything shaped like an IPv4 address in quotes
	var network_name: RegEx = RegEx.create_from_string(NETWORK_NAMES)
	var address: RegEx = RegEx.create_from_string(QUOTED_IPV4_ADDRESS)
	var findings: Array[String] = []
	for path: String in scanned:
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		for line_index: int in range(lines.size()):
			var found: RegExMatch = network_name.search(_scanner.code_only(lines[line_index]))
			if found != null:
				findings.append("%s:%d mentions %s" % [path, line_index + 1, found.get_string()])
			if address.search(_scanner.code_and_strings(lines[line_index])) != null:
				findings.append("%s:%d holds an address" % [path, line_index + 1])
	# Then nothing is found, and each finding names the file and line
	assert_eq(findings, [] as Array[String], "Only connection/local_network_*.gd may know about the network.")
