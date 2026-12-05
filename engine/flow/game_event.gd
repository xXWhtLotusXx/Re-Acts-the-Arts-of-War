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
	# Plain-English implementation:
	# 1. Copy the event.
	# 2. If viewer equals private_viewer, merge private_details over
	#    public_details in the copy.
	# 3. In every case clear the copy's private_details and set private_viewer
	#    to NO_PRIVATE_VIEWER, so the copy can't leak further.
	assert(false, "not implemented: step 1.1")
	return null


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
