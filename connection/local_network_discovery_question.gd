class_name LocalNetworkDiscoveryQuestion
extends RefCounted

## A phone's question on the Wi-Fi, as read by a table. Plain data.

## The session token asked for, or "" for "which tables are here?".
var session_token: String


func _init(asked_session_token: String) -> void:
	# Plain-English implementation:
	# 1. Keep the session token asked for ("" for any table).
	session_token = asked_session_token
