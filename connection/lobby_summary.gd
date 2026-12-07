class_name LobbySummary
extends RefCounted

## What the table's lobby screen shows: the stage, the lobby's name and
## visibility once the first phone has created it, and who sits where with
## which Artist. Never the password or any token.

var stage: MatchCoordinator.Stage
var lobby_name: String
var visibility: LobbyListing.Visibility
## The seats with a phone in them, in seat order.
var seated_players: Array[int] = []
## Seat -> the Artist it has chosen, for seats that have chosen.
var artist_choices: Dictionary[int, StringName] = {}
