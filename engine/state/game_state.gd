class_name GameState
extends RefCounted

## The complete state of one match, as plain data. Rules never change a GameState
## they are given; they work on a copy and return it (pure rules). Everything here
## round-trips through to_dict()/from_dict(), which is what saving, replaying and
## future rollback rely on.

enum Outcome {
	IN_PROGRESS,
	PLAYER_ONE_WINS,
	PLAYER_TWO_WINS,
	TIE,
}

var turn_number: int
var turn_player: int
var first_player: int
var phase: Phase.Kind
var players: Array[PlayerState]
var units: Dictionary[int, Unit]
var next_unit_id: int
var board: Board
var chain: Chain
var masterpiece: MasterpieceZone
var random_number_generator: SeededRandomNumberGenerator
## The question waiting for an answer, or null when the game is over.
var pending_choice: PendingChoice
## Counts every question ever asked, so each gets a unique choice_id and a stale
## answer to an old question is rejected.
var choices_asked: int
## The one resolution in progress, or null. Only one can be open at a time:
## triggers that fire during a resolution run inside that same re-run (same
## record, same answer list), so the first unanswered question in run order is
## always the single pending question.
var open_resolution: ResolutionRecord
## How far setup has got, so setup can pause on a question (for example where to
## summon) and continue after the answer: the number of Artists whose setup has
## finished (0, 1 or 2); opening hands are dealt once it reaches 2.
var artists_set_up: int
var outcome: Outcome


## A deep, independent copy. Rules call this first and only ever change the copy.
func copy() -> GameState:
	# Plain-English implementation:
	# 1. Return GameState.from_dict(to_dict()). Simple and obviously correct;
	#    optimize only if a measurement says so (step 6.6 records timings).
	assert(false, "not implemented: step 1.1")
	return null


## Every field under its own name with keys sorted at every level, so two equal
## states always produce identical bytes. No floats are stored anywhere in state.
func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Build a dictionary of every field above; nested objects use their own
	#    to_dict(); `units` is keyed by unit id in ascending order.
	# 2. Insert keys in sorted order at every level (var_to_bytes keeps
	#    insertion order, so this is what makes the fingerprint stable).
	assert(false, "not implemented: step 1.1")
	return {}


static func from_dict(data: Dictionary) -> GameState:
	# Plain-English implementation:
	# 1. Rebuild every field with the matching from_dict; assert on missing keys.
	assert(false, "not implemented: step 1.1")
	return null


## SHA-256 (hex) of var_to_bytes(to_dict()).
func fingerprint() -> String:
	# Plain-English implementation:
	# 1. Feed var_to_bytes(to_dict()) to a HashingContext set to SHA-256.
	# 2. Return the digest as lowercase hex.
	assert(false, "not implemented: step 1.1")
	return ""


## What `viewer` may see. `viewer` is a player index, or GameView.TABLE for the
## shared table screen, which sees only public information.
func view_for(viewer: int) -> GameView:
	# Plain-English implementation:
	# 1. Start from to_dict().
	# 2. Replace every hand the viewer does not own with its card count only
	#    (the table owns no hand, so it sees counts for both).
	# 3. Replace both decks with their sizes (deck order is secret even from the
	#    owner).
	# 4. For every face-down chain slot the viewer does not own, blank the card id
	#    but keep the slot number and owner.
	# 5. Reduce the open resolution, if any, to exactly these keys:
	#    "kind", "controlling_player", "chain_slot_index", "source".
	#    "source" is the BehaviourReference's to_dict(): every field is public
	#    (played cards, Artists, passives and units are all on view), except that
	#    card_id is blanked for viewers who don't own the chain slot when that
	#    slot is face down (Fortune Teller, ruling R6).
	#    Dropped: starting_state (a full copy of the hidden information above),
	#    answers (they can reveal private choices, such as which hand card was
	#    picked) and reported_event_count (engine bookkeeping).
	# 6. Keep everything public: board, tokens, discard piles, Masterpiece zone,
	#    damage, exhausted units, the pending question.
	# 7. Wrap the result in a GameView for `viewer`.
	assert(false, "not implemented: step 1.1")
	return null
