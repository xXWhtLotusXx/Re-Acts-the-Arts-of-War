class_name PlayerState
extends RefCounted

## Everything one player owns besides their units on the board. Plain data.

const HAND_LIMIT: int = 6
const DAMAGE_TO_LOSE: int = 3

var player_index: int
var artist_id: StringName
## True for Artists with a 30-card deck. The Painter and the Animator have none;
## they never lose for being unable to draw (ruling R4).
var has_deck: bool
var hand: Array[StringName]
## Top of the deck is the last element.
var deck: Array[StringName]
var discard_pile: Array[StringName]
## Each damage turns one of the three Masterpiece cards face down (rulebook).
var damage: int
## Masterpiece card positions (0, 1, 2 in mural order) not currently in the
## Masterpiece zone. A replaced card returns here (ruling Q2).
var masterpiece_supply: Array[int]
var is_ascended: bool


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return every field above under its own name, keys sorted.
	# 2. Keep array order as-is: hand, deck and discard order are game state.
	return {
		"artist_id": artist_id,
		"damage": damage,
		"deck": deck.duplicate(),
		"discard_pile": discard_pile.duplicate(),
		"hand": hand.duplicate(),
		"has_deck": has_deck,
		"is_ascended": is_ascended,
		"masterpiece_supply": masterpiece_supply.duplicate(),
		"player_index": player_index,
	}


static func from_dict(data: Dictionary) -> PlayerState:
	# Plain-English implementation:
	# 1. Create a PlayerState and copy every field; a missing key stops with a script error.
	var player: PlayerState = PlayerState.new()
	player.artist_id = data["artist_id"]
	player.damage = data["damage"]
	player.deck.assign(data["deck"])
	player.discard_pile.assign(data["discard_pile"])
	player.hand.assign(data["hand"])
	player.has_deck = data["has_deck"]
	player.is_ascended = data["is_ascended"]
	player.masterpiece_supply.assign(data["masterpiece_supply"])
	player.player_index = data["player_index"]
	return player
