class_name AnimatedMatchPresenter
extends MatchPresenter

## Shows the table's events one at a time: each event becomes motions on the
## board, the characters, the card rows, the camera and the announcements, and
## the next event waits until they finish. When the queue drains, the screen
## settles on the last view given, so a missed or misread event can't leave it
## wrong for long.

## How long an event with nothing to animate holds the screen.
const QUIET_EVENT_MILLISECONDS: int = 0

var _board: BoardDisplay
var _card_rows: CardRowsDisplay
var _camera: CameraRig
var _character_factory: CharacterPresentationFactory
## Where new characters are added in the scene tree.
var _character_parent: Node3D
var _effects: VisualEffectPlayer
var _announcements: TableAnnouncements
var _visuals: VisualsCatalog
## Unit id -> its presentation, for the units on the board now.
var _characters: Dictionary[int, CharacterPresentation] = {}
var _queued_events: Array[GameEvent] = []
var _view_after_queue: GameView
## Milliseconds before the next queued event may start.
var _milliseconds_until_next_event: int = 0
## Player index -> Artist id, from the last view.
var _artist_of_player: Dictionary[int, StringName] = {}


func _init(board: BoardDisplay, card_rows: CardRowsDisplay, camera: CameraRig, character_factory: CharacterPresentationFactory, character_parent: Node3D, effects: VisualEffectPlayer, announcements: TableAnnouncements, visuals: VisualsCatalog) -> void:
	# Plain-English implementation:
	# 1. Keep every display, the character factory and parent, the effect
	#    player, the announcements and the visuals catalog.
	assert(false, "not implemented: step 4.2")


func show_view(view: GameView) -> void:
	# Plain-English implementation:
	# 1. Read each player's Artist from the view; lay player 0's Artist's mat
	#    under the near half and player 1's under the far half.
	# 2. Remove every character, then create one per unit in the view through
	#    the factory and stand it in its zone, exhausted or not, with its
	#    tokens, glowing if its Artist is Ascended.
	# 3. Show every zone's tokens and tile.
	# 4. Show the React Chain slots (face, or the card back when the table
	#    can't see the card) and the Masterpiece row.
	# 5. Show or clear the "check your controller" banner from the view's
	#    pending question (answering_player only; the table never has options).
	# 6. Frame the whole table and forget any queued events.
	assert(false, "not implemented: step 4.2")


func present(events: Array[GameEvent], view_after: GameView) -> void:
	# Plain-English implementation:
	# 1. Add the events to the end of the queue and keep view_after as the
	#    view to settle on once the queue drains.
	assert(false, "not implemented: step 4.2")


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Move the camera, every character and the effect player on by the
	#    elapsed milliseconds (nothing on the table moves on Godot's own clock).
	# 2. Count the elapsed milliseconds off the wait before the next event.
	# 3. While the wait is over and events are queued, take the next event and
	#    show it (_show_event), which sets the next wait to the longest motion
	#    it started.
	# 4. When the queue is empty and the wait is over, settle on the kept view
	#    once (_settle_on), then forget it.
	assert(false, "not implemented: step 4.2")


func is_idle() -> bool:
	# Plain-English implementation:
	# 1. Return true when no event is queued, the wait is over and there is no
	#    view left to settle on.
	assert(false, "not implemented: step 4.2")
	return false


## Makes the table match a view without rebuilding what already matches, and
## without moving the camera: a missed or misread event is corrected here.
func _settle_on(view: GameView) -> void:
	# Plain-English implementation:
	# 1. Create characters for units the screen lacks, free those for units
	#    the view no longer has, and stand every other one in its zone,
	#    exhausted or not, with its tokens and Ascended glow, with no motion.
	# 2. Show each zone's tokens and tile where they differ.
	# 3. Show the chain and Masterpiece row where they differ.
	# 4. Show or clear the banner from the view's pending question.
	assert(false, "not implemented: step 4.2")


func _show_event(event: GameEvent) -> int:
	# Plain-English implementation:
	# 1. Match on the event's kind, and return how long its motions take:
	#    CARD_PLAYED_TO_CHAIN -> announce the card big (its face, or the back
	#      when the table can't see it), then put it in its chain slot;
	#    CHAIN_SLOT_RESOLVING -> lean towards where the slot's effect lands
	#      (the zone or unit of the next event that has one) and play that card
	#      effect's own visual effect there;
	#    CHAIN_SLOT_RESOLVED -> take its card off the chain;
	#    CHAIN_CLEARED -> empty the chain and frame the whole table;
	#    UNIT_MOVED, UNITS_SWAPPED -> slide; a move marked "jumped" hops, one
	#      marked "teleported" blinks;
	#    UNIT_MOVE_FAILED -> a small shake in place;
	#    UNIT_SUMMONED -> create the character, appear, the summon effect;
	#    UNIT_REMOVED -> vanish, the vanish effect, then free it;
	#    UNIT_EXHAUSTED, UNIT_REFRESHED -> lean or straighten;
	#    TOKENS_ADDED, TOKENS_REMOVED -> update the zone's or unit's tokens;
	#    ZONE_TILE_PLACED -> show the tile;
	#    HIT_PREVENTED -> the Block shatter effect;
	#    HIT_ON_EMPTY_ZONE -> the empty-zone hit effect;
	#    ARTIST_DAMAGED -> flash the Artist and the damage effect;
	#    MASTERPIECE_CARD_PLACED, _RETURNED, MASTERPIECE_SLOTS_SWAPPED -> update
	#      the Masterpiece row, each card's face found by its Artist and card
	#      position;
	#    ARTIST_ASCENDED -> the Masterpiece completed effect over the slots it
	#      emptied ("completed_slots"), empty them, then glow and the Ascend
	#      effect;
	#    ARTIST_DESCENDED -> glow off and the Descend effect;
	#    every other kind -> nothing to animate (QUIET_EVENT_MILLISECONDS).
	# 2. The banner follows questions, not events: settled from each view.
	assert(false, "not implemented: steps 4.2 to 4.5")
	return QUIET_EVENT_MILLISECONDS
