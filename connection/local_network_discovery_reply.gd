class_name LocalNetworkDiscoveryReply
extends RefCounted

## A table's reply on the Wi-Fi, as read by a phone: what its listing says and
## the port to connect to. Plain data.

var listing: LobbyListing
var port: int


func _init(replied_listing: LobbyListing, replied_port: int) -> void:
	# Plain-English implementation:
	# 1. Keep the listing and the port.
	listing = replied_listing
	port = replied_port
