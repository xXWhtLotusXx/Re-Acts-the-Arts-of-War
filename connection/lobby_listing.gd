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
const SHORTEST_PASSWORD: int = 4
const LONGEST_PASSWORD: int = 64
## A table has two seats, so a listing never has more free.
const MOST_SEATS_FREE: int = 2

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
