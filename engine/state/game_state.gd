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
## How far the current phase has got, so a phase that pauses on a question (or on
## a passive's question) carries on where it stopped. Back to 0 on every phase
## change.
var phase_step: int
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
## Passives that fired on events the phase rules produced, waiting to resolve one
## at a time, in order, before the phase moves on.
var queued_triggers: Array[QueuedTrigger]
## How far setup has got, so setup can pause on a question (for example where to
## summon) and continue after the answer: the number of Artists whose setup has
## finished (0, 1 or 2); opening hands are dealt once it reaches 2.
var artists_set_up: int
var outcome: Outcome


## A deep, independent copy. Rules call this first and only ever change the copy.
## Simple and obviously correct; optimize only if a measurement says so (step 6.6
## records timings).
func copy() -> GameState:
	# Plain-English implementation:
	# 1. Return GameState.from_dict(to_dict()). Simple and obviously correct;
	#    optimize only if a measurement says so (step 6.6 records timings).
	return GameState.from_dict(to_dict())


## Every field under its own name with keys sorted at every level, so two equal
## states always produce identical bytes (var_to_bytes keeps insertion order). No
## floats are stored anywhere in state.
func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Build a dictionary of every field above; nested objects use their own
	#    to_dict(); `units` is keyed by unit id in ascending order.
	# 2. Insert keys in sorted order at every level (var_to_bytes keeps
	#    insertion order, so this is what makes the fingerprint stable).
	var saved_players: Array[Dictionary] = []
	for player: PlayerState in players:
		saved_players.append(player.to_dict())
	var saved_triggers: Array[Dictionary] = []
	for trigger: QueuedTrigger in queued_triggers:
		saved_triggers.append(trigger.to_dict())
	var unit_ids: Array = units.keys()
	unit_ids.sort()
	var saved_units: Dictionary = {}
	for unit_id: int in unit_ids:
		saved_units[unit_id] = units[unit_id].to_dict()
	return {
		"artists_set_up": artists_set_up,
		"board": board.to_dict(),
		"chain": chain.to_dict(),
		"choices_asked": choices_asked,
		"first_player": first_player,
		"masterpiece": masterpiece.to_dict(),
		"next_unit_id": next_unit_id,
		"open_resolution": null if open_resolution == null else open_resolution.to_dict(),
		"outcome": outcome,
		"pending_choice": null if pending_choice == null else pending_choice.to_dict(),
		"phase": phase,
		"phase_step": phase_step,
		"players": saved_players,
		"queued_triggers": saved_triggers,
		"random_number_generator": random_number_generator.to_dict(),
		"turn_number": turn_number,
		"turn_player": turn_player,
		"units": saved_units,
	}


static func from_dict(data: Dictionary) -> GameState:
	# Plain-English implementation:
	# 1. Rebuild every field with the matching from_dict (open_resolution and
	#    pending_choice may be null); a missing key stops with a script error.
	var state: GameState = GameState.new()
	state.artists_set_up = data["artists_set_up"]
	state.board = Board.from_dict(data["board"])
	state.chain = Chain.from_dict(data["chain"])
	state.choices_asked = data["choices_asked"]
	state.first_player = data["first_player"]
	state.masterpiece = MasterpieceZone.from_dict(data["masterpiece"])
	state.next_unit_id = data["next_unit_id"]
	var saved_resolution: Variant = data["open_resolution"]
	state.open_resolution = null if saved_resolution == null else ResolutionRecord.from_dict(saved_resolution)
	state.outcome = data["outcome"]
	var saved_choice: Variant = data["pending_choice"]
	state.pending_choice = null if saved_choice == null else PendingChoice.from_dict(saved_choice)
	state.phase = data["phase"]
	state.phase_step = data["phase_step"]
	for saved_trigger: Dictionary in data["queued_triggers"]:
		state.queued_triggers.append(QueuedTrigger.from_dict(saved_trigger))
	for saved_player: Dictionary in data["players"]:
		state.players.append(PlayerState.from_dict(saved_player))
	state.random_number_generator = SeededRandomNumberGenerator.from_dict(data["random_number_generator"])
	state.turn_number = data["turn_number"]
	state.turn_player = data["turn_player"]
	var saved_units: Dictionary = data["units"]
	for unit_id: int in saved_units:
		state.units[unit_id] = Unit.from_dict(saved_units[unit_id])
	return state


## SHA-256 (hex) of var_to_bytes(to_dict()).
func fingerprint() -> String:
	# Plain-English implementation:
	# 1. Feed var_to_bytes(to_dict()) to a HashingContext set to SHA-256.
	# 2. Return the digest as lowercase hex.
	var hashing: HashingContext = HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(var_to_bytes(to_dict()))
	return hashing.finish().hex_encode()


## What `viewer` may see. `viewer` is a player index, or GameView.TABLE for the
## shared table screen, which sees only public information. Hidden:
## - the random number generator's position (PCG32 can be run backwards, which
##   would reveal past shuffles and predict future ones);
## - hands, except their owner's; deck order, from everyone (sizes stay visible);
## - the pending question's options, except to the player answering it (a
##   play-or-pass question lists that player's hand cards);
## - a face-down chain card's identity, except to its owner (ruling R6);
## - a paused resolution's starting state, answers and event bookkeeping.
## Everything else is public: board, tokens, discard piles, Masterpiece zone,
## damage, exhausted units.
func view_for(viewer: int) -> GameView:
	# Plain-English implementation:
	# 1. Start from to_dict() and remove the random number generator (PCG32 can be
	#    run backwards, which would reveal past and future shuffles).
	# 2. For every player, replace the deck with deck_size (deck order is secret
	#    even from the owner) and add hand_size; remove the hand unless the viewer
	#    owns it (the table owns no hand, so it sees only sizes).
	# 3. If a question is pending and the viewer isn't the one answering it,
	#    replace it with answering_player, choice_id, kind and prompt. Not even
	#    the number of options: a play-or-pass question's count is how many
	#    playable cards that player holds (found by the non-interference test,
	#    step 3.2).
	# 4. For every face-down chain slot the viewer does not own, blank the
	#    source's card_id, effect_index and unit_id, but keep the slot number and
	#    owner (Fortune Teller, ruling R6).
	# 5. Reduce the open resolution, if any, to exactly "kind",
	#    "controlling_player", "chain_slot_index" and "source" (the source's
	#    to_dict(), with the card identity blanked the same way when its chain
	#    slot was hidden in step 4). Everything else is dropped: starting_state
	#    (a full copy of the hidden information), answers (they can reveal private
	#    choices) and the question and event bookkeeping.
	# 6. Show each queued trigger's event only as the viewer may see it
	#    (GameEvent.as_seen_by): a passive can fire on a draw, whose card id is
	#    private.
	# 7. Everything else stays public: board, tokens, discard piles, Masterpiece
	#    zone, damage, exhausted units.
	# 8. Wrap a key-sorted copy of the result in a GameView for `viewer`.
	var visible_state: Dictionary = to_dict()
	visible_state.erase("random_number_generator")

	var visible_players: Array[Dictionary] = []
	for player: PlayerState in players:
		var visible_player: Dictionary = player.to_dict()
		visible_player.erase("deck")
		visible_player["deck_size"] = player.deck.size()
		if player.player_index != viewer:
			visible_player.erase("hand")
		visible_player["hand_size"] = player.hand.size()
		visible_players.append(visible_player)
	visible_state["players"] = visible_players

	if pending_choice != null and pending_choice.answering_player != viewer:
		visible_state["pending_choice"] = {
			"answering_player": pending_choice.answering_player,
			"choice_id": pending_choice.choice_id,
			"kind": pending_choice.kind,
			"prompt": pending_choice.prompt,
		}

	var hidden_slot_indexes: Array[int] = []
	for saved_slot: Dictionary in visible_state["chain"]["slots"]:
		if saved_slot["is_face_down"] and saved_slot["owner_player"] != viewer:
			hidden_slot_indexes.append(saved_slot["index"])
			_hide_card_identity(saved_slot["source"])

	if open_resolution != null:
		var visible_source: Dictionary = open_resolution.source.to_dict()
		if hidden_slot_indexes.has(open_resolution.chain_slot_index):
			_hide_card_identity(visible_source)
		visible_state["open_resolution"] = {
			"chain_slot_index": open_resolution.chain_slot_index,
			"controlling_player": open_resolution.controlling_player,
			"kind": open_resolution.kind,
			"source": visible_source,
		}

	var visible_triggers: Array[Dictionary] = []
	for trigger: QueuedTrigger in queued_triggers:
		var visible_trigger: Dictionary = trigger.to_dict()
		visible_trigger["event"] = trigger.event.as_seen_by(viewer).to_dict()
		visible_triggers.append(visible_trigger)
	visible_state["queued_triggers"] = visible_triggers

	var view: GameView = GameView.new()
	view.viewer = viewer
	view.visible_state = KeyOrder.sorted_copy(visible_state)
	return view


## Blanks every field of a saved card reference that could identify the card:
## its id, which effect box, and which unit's Ability card it is.
func _hide_card_identity(saved_reference: Dictionary) -> void:
	# Plain-English implementation:
	# 1. Blank the card id, and set the effect index and unit id to -1.
	saved_reference["card_id"] = &""
	saved_reference["effect_index"] = -1
	saved_reference["unit_id"] = -1
