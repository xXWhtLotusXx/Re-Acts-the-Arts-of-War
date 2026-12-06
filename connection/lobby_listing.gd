class_name LobbyListing
extends RefCounted

## What a phone's lobby list shows about one table: its lobby's name, whether it
## is public or private (a lock, and a password to type), and whether a seat is
## free. Plain data. Local play lists the tables on the Wi-Fi; internet play
## will list lobbies from a server, the same way (vetting rule V23).

enum Visibility {
	## No phone has created this table's lobby yet; the first to join creates it.
	WAITING_FOR_CREATOR = 0,
	## Anyone may join.
	PUBLIC = 1,
	## Joining needs the password the creator set.
	PRIVATE = 2,
}

## Longest lobby name and password a creator may set, and the shortest password.
const LONGEST_LOBBY_NAME: int = 24
const SHORTEST_PASSWORD: int = 6
const LONGEST_PASSWORD: int = 64
## A table has two seats, so a listing never has more free.
const MOST_SEATS_FREE: int = 2
## Characters a lobby name may not hold, so one table's name can't imitate
## another's: control characters, and invisible or direction-changing marks
## (zero-width spaces and joiners, left-to-right and right-to-left marks,
## embeddings, overrides and isolates, line and paragraph separators, the byte
## order mark).
const UNSAFE_NAME_CHARACTERS: Array[int] = [
	0x200B, 0x200C, 0x200D, 0x200E, 0x200F, 0x202A, 0x202B, 0x202C, 0x202D,
	0x202E, 0x2028, 0x2029, 0x2066, 0x2067, 0x2068, 0x2069, 0xFEFF,
]

## Which table session this is (the same token as the table's QR code).
var session_token: String
## The name the creator gave the lobby ("" while waiting for a creator).
var lobby_name: String
var visibility: Visibility
var seats_free: int


func _init(listed_session_token: String, listed_lobby_name: String, listed_visibility: Visibility, listed_seats_free: int) -> void:
	# Plain-English implementation:
	# 1. Keep the session token, lobby name, visibility and free seats.
	session_token = listed_session_token
	lobby_name = listed_lobby_name
	visibility = listed_visibility
	seats_free = listed_seats_free


## Whether the lobby name is safe to show: no control characters (below 0x20,
## or 0x7F to 0x9F) and none of UNSAFE_NAME_CHARACTERS.
func has_a_safe_name() -> bool:
	# Plain-English implementation:
	# 1. Return false at the first control or unsafe character; otherwise true.
	for character_index: int in range(lobby_name.length()):
		var code: int = lobby_name.unicode_at(character_index)
		if code < 0x20 or (code >= 0x7F and code <= 0x9F) or UNSAFE_NAME_CHARACTERS.has(code):
			return false
	return true
