class_name GameEvent
extends RefCounted

## Something that happened, for the table to animate and phones to show. An event
## may carry a private part only one player may see (for example which card was
## drawn); as_seen_by() removes it for everyone else.

enum Kind {
	MATCH_STARTED,
	FIRST_PLAYER_CHOSEN,
	TURN_STARTED,
	PHASE_CHANGED,
	CARD_DRAWN,
	DRAW_FAILED_HAND_FULL,
	CARD_DISCARDED,
	CARD_PLAYED_TO_CHAIN,
	PRIORITY_PASSED,
	CHAIN_RESOLUTION_STARTED,
	CHAIN_SLOT_RESOLVED,
	CHAIN_CLEARED,
	UNIT_MOVED,
	UNIT_MOVE_FAILED,
	UNITS_SWAPPED,
	UNIT_SUMMONED,
	UNIT_REMOVED,
	UNIT_EXHAUSTED,
	UNIT_REFRESHED,
	TOKENS_ADDED,
	TOKENS_REMOVED,
	ZONE_TILE_PLACED,
	HIT_PREVENTED,
	HIT_ON_EMPTY_ZONE,
	ARTIST_DAMAGED,
	MASTERPIECE_CARD_PLACED,
	MASTERPIECE_CARD_RETURNED,
	MASTERPIECE_SLOTS_SWAPPED,
	ARTIST_ASCENDED,
	ARTIST_DESCENDED,
	GAME_ENDED,
}

## Viewer value meaning "no private part".
const NO_PRIVATE_VIEWER: int = -2

var kind: Kind
## What everyone may see.
var public_details: Dictionary
## What only `private_viewer` may see, merged over public_details for them.
var private_details: Dictionary
var private_viewer: int


## This event as `viewer` (a player index or GameView.TABLE) may see it.
func as_seen_by(viewer: int) -> GameEvent:
	var seen_event: GameEvent = GameEvent.new()
	seen_event.kind = kind
	seen_event.public_details = public_details.duplicate(true)
	if viewer == private_viewer:
		seen_event.public_details.merge(private_details.duplicate(true), true)
	seen_event.private_details = {}
	seen_event.private_viewer = NO_PRIVATE_VIEWER
	return seen_event


## The units that entered a zone in this event: unit id -> the zone entered.
## Moving and swapping count as entering; summoning does not (rulebook).
func entered_zones() -> Dictionary[int, Vector2i]:
	var entered: Dictionary[int, Vector2i] = {}
	match kind:
		Kind.UNIT_MOVED:
			entered[public_details["unit_id"]] = public_details["to"]
		Kind.UNITS_SWAPPED:
			entered[public_details["first_unit_id"]] = public_details["first_to"]
			entered[public_details["second_unit_id"]] = public_details["second_to"]
	return entered


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return every field, keys sorted at every level.
	assert(false, "not implemented: step 1.2")
	return {}


static func from_dict(data: Dictionary) -> GameEvent:
	# Plain-English implementation:
	# 1. Copy every field; assert on a missing key.
	assert(false, "not implemented: step 1.2")
	return null
