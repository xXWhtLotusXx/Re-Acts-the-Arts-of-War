class_name AnimatedMatchPresenter
extends MatchPresenter

## Shows the table's events one at a time: each event becomes motions on the
## board, the characters, the card rows, the camera and the announcements, and
## the next event waits until they finish. When the queue drains, the screen
## settles on the last view given, so a missed or misread event can't leave it
## wrong for long.

## How long an event with nothing to animate holds the screen.
const QUIET_EVENT_MILLISECONDS: int = 0
## A short pause after a slot resolves or the chain clears, so steps read apart.
const BEAT_MILLISECONDS: int = 150
## The Ascend effect gathers gold into the standee for this long before the
## standee flashes and rises (table/effects/ascend.tscn's gather).
const ASCEND_GATHER_MILLISECONDS: int = 300

var _board: BoardDisplay
var _card_rows: CardRowsDisplay
var _camera: CameraRig
var _character_factory: CharacterPresentationFactory
## Where new characters are added in the scene tree.
var _character_parent: Node3D
var _effects: VisualEffectPlayer
var _announcements: TableAnnouncements
var _ascension: AscensionPresentation
var _visuals: VisualsCatalog
## Unit id -> its presentation, and the zone it stands in, for the units on
## the board now.
var _characters: Dictionary[int, CharacterPresentation] = {}
var _unit_zones: Dictionary[int, Vector2i] = {}
## Unit id -> the tokens attached to it, as shown.
var _unit_tokens: Dictionary[int, Dictionary] = {}
## Removed characters still vanishing, and the milliseconds each has left.
var _vanishing: Array[CharacterPresentation] = []
var _vanishing_milliseconds: Array[int] = []
var _queued_events: Array[GameEvent] = []
var _view_after_queue: GameView
## The latest view given (shown, or to settle on), for finding each Artist.
var _latest_view: GameView
## Milliseconds before the next queued event may start.
var _milliseconds_until_next_event: int = 0
## Player index -> Artist id, from the last view.
var _artist_of_player: Dictionary[int, StringName] = {}
## Masterpiece slot -> [owner, card position], as shown.
var _masterpiece_shown: Dictionary[int, Array] = {}
## Chain slot -> [owner, card id], as shown (a face-down card turning face up
## keeps its owner but changes its id).
var _chain_shown: Dictionary[int, Array] = {}
## The player whose chain slot is resolving: shared effects it causes (hits,
## Blocks, removals) take their Artist's palette. -1 outside a resolution.
var _acting_player: int = -1
## Steps of an event still to show, each run when the wait before it is over
## (the Ascension's awakening, then its column); each returns its time.
var _follow_ups: Array[Callable] = []


func _init(board: BoardDisplay, card_rows: CardRowsDisplay, camera: CameraRig, character_factory: CharacterPresentationFactory, character_parent: Node3D, effects: VisualEffectPlayer, announcements: TableAnnouncements, ascension: AscensionPresentation, visuals: VisualsCatalog) -> void:
	# Plain-English implementation:
	# 1. Keep every display, the character factory and parent, the effect
	#    player, the announcements, the Ascension presentation and the
	#    visuals catalog.
	_board = board
	_card_rows = card_rows
	_camera = camera
	_character_factory = character_factory
	_character_parent = character_parent
	_effects = effects
	_announcements = announcements
	_ascension = ascension
	_visuals = visuals


func show_view(view: GameView) -> void:
	# Plain-English implementation:
	# 1. Read each player's Artist from the view; lay player 0's Artist's mat
	#    under the near half and player 1's under the far half.
	# 2. Forget everything from an earlier match: every character (vanishing
	#    ones too), both card rows, the played card shown big.
	# 3. Settle on the view (which creates one character per unit, and shows
	#    the tokens, tiles, card rows and banner).
	# 4. Frame the whole table and forget any queued events.
	_read_artists(view)
	_latest_view = view
	_board.show_mats(_visuals_of(0).playmat, _visuals_of(1).playmat)
	for character: CharacterPresentation in _characters.values() + _vanishing:
		character.queue_free()
	_characters.clear()
	_vanishing.clear()
	_vanishing_milliseconds.clear()
	_unit_zones.clear()
	_unit_tokens.clear()
	_card_rows.clear_chain()
	_chain_shown.clear()
	for slot: int in _masterpiece_shown.keys():
		_card_rows.show_masterpiece_card(slot, null, MasterpieceZone.EMPTY, Color.WHITE)
	_masterpiece_shown.clear()
	_announcements.clear_card_played()
	_settle_on(view)
	_camera.frame_whole_table()
	_queued_events.clear()
	_follow_ups.clear()
	_acting_player = -1
	_view_after_queue = null
	_milliseconds_until_next_event = 0


func present(events: Array[GameEvent], view_after: GameView) -> void:
	# Plain-English implementation:
	# 1. Add the events to the end of the queue and keep view_after as the
	#    view to settle on once the queue drains (null: don't settle, which
	#    lets tests see what the events alone showed).
	# 2. A new batch means the last question was answered, so clear the
	#    banner until the settled view says who must answer next.
	_queued_events.append_array(events)
	_view_after_queue = view_after
	if view_after != null:
		_latest_view = view_after
	_announcements.clear_check_controller()


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Move every character, the effect player, the announcements and the
	#    Ascension presentation on by the elapsed milliseconds (nothing on the
	#    table moves on Godot's own clock); free characters that finished
	#    vanishing.
	# 2. Count the elapsed milliseconds off the wait before the next event.
	# 3. While the wait is over: run the next follow-up step of the last
	#    event if there is one, else take the next queued event and show it
	#    (_show_event); either sets the next wait to the longest motion it
	#    started.
	# 4. When the queue is empty and the wait is over, settle on the kept view
	#    once (_settle_on), then forget it.
	for character: CharacterPresentation in _characters.values():
		character.advance(elapsed_milliseconds)
	_effects.advance(elapsed_milliseconds)
	_announcements.advance(elapsed_milliseconds)
	_ascension.advance(elapsed_milliseconds)
	for index: int in range(_vanishing.size() - 1, -1, -1):
		_vanishing[index].advance(elapsed_milliseconds)
		_vanishing_milliseconds[index] -= elapsed_milliseconds
		if _vanishing_milliseconds[index] <= 0:
			_vanishing[index].queue_free()
			_vanishing.remove_at(index)
			_vanishing_milliseconds.remove_at(index)

	_milliseconds_until_next_event = max(_milliseconds_until_next_event - elapsed_milliseconds, 0)
	while _milliseconds_until_next_event == 0 and not (_follow_ups.is_empty() and _queued_events.is_empty()):
		if not _follow_ups.is_empty():
			_milliseconds_until_next_event = _follow_ups.pop_front().call()
		else:
			_milliseconds_until_next_event = _show_event(_queued_events.pop_front())
	if _milliseconds_until_next_event == 0 and _queued_events.is_empty() and _follow_ups.is_empty() and _view_after_queue != null:
		_settle_on(_view_after_queue)
		_view_after_queue = null


func is_idle() -> bool:
	# Plain-English implementation:
	# 1. Return true when no event or follow-up step is queued, the wait is
	#    over and there is no view left to settle on.
	return _queued_events.is_empty() and _follow_ups.is_empty() and _milliseconds_until_next_event == 0 and _view_after_queue == null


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
	_read_artists(view)
	var state: Dictionary = view.visible_state
	var units: Dictionary = state["units"]
	for unit_id: int in _characters.keys():
		if not units.has(unit_id):
			_characters[unit_id].queue_free()
			_characters.erase(unit_id)
			_unit_zones.erase(unit_id)
			_unit_tokens.erase(unit_id)
	for unit_id: int in units:
		var unit: Dictionary = units[unit_id]
		var owner_player: int = unit["owner_player"]
		if not _characters.has(unit_id):
			_add_character(unit_id, unit["definition_id"], owner_player)
		var character: CharacterPresentation = _characters[unit_id]
		character.stand_at(_board.zone_position(unit["zone"]))
		_unit_zones[unit_id] = unit["zone"]
		character.show_exhausted(unit["is_exhausted"])
		var tokens: Dictionary[StringName, int] = {}
		tokens.assign(unit["tokens"])
		if _unit_tokens.get(unit_id, {}) != tokens:
			character.show_tokens(tokens)
			_unit_tokens[unit_id] = tokens
		var is_artist: bool = unit["kind"] == Unit.Kind.ARTIST
		character.show_ascended(is_artist and state["players"][owner_player]["is_ascended"])

	var zone_tokens: Dictionary = state["board"]["zone_tokens"]
	var zone_tiles: Dictionary = state["board"]["zone_tiles"]
	for column: int in range(Board.WIDTH):
		for row: int in range(Board.DEPTH):
			var zone: Vector2i = Vector2i(column, row)
			var tokens_in_zone: Dictionary[StringName, int] = {}
			tokens_in_zone.assign(zone_tokens.get(zone, {}))
			if _board.zone_tokens_shown(zone) != tokens_in_zone:
				_board.show_zone_tokens(zone, tokens_in_zone)
			var tile: StringName = zone_tiles.get(zone, &"")
			if _board.zone_tile_shown(zone) != tile:
				_board.show_zone_tile(zone, tile)

	var slots_in_view: Array[int] = []
	for slot: Dictionary in state["chain"]["slots"]:
		slots_in_view.append(slot["index"])
		if _chain_shown.get(slot["index"], []) != [slot["owner_player"], slot["source"]["card_id"]]:
			_show_chain_card(slot["index"], slot["source"]["card_id"], slot["owner_player"])
	for slot_number: int in _chain_shown.keys():
		if not slots_in_view.has(slot_number):
			_remove_chain_card(slot_number)

	var owners: Array = state["masterpiece"]["slot_owner"]
	var positions: Array = state["masterpiece"]["slot_card_position"]
	for slot: int in range(owners.size()):
		_show_masterpiece_slot(slot, owners[slot], positions[slot])

	var pending: Variant = state["pending_choice"]
	if pending == null:
		_announcements.clear_check_controller()
	elif _announcements.banner_player() != pending["answering_player"]:
		var answering_player: int = pending["answering_player"]
		_announcements.show_check_controller(answering_player, _visuals_of(answering_player).colour)


func _show_event(event: GameEvent) -> int:
	# Plain-English implementation:
	# 1. Match on the event's kind, and return how long its motions take:
	#    CARD_PLAYED_TO_CHAIN -> announce the card big (its face, or the back
	#      when the table can't see it), and put it in its chain slot;
	#    CHAIN_SLOT_RESOLVING -> its owner is now the acting player; play
	#      that card effect's own visual effect where it lands (its target
	#      zone, else its unit, else its owner's Artist);
	#    CHAIN_SLOT_RESOLVED -> take its card off the chain;
	#    CHAIN_CLEARED -> empty the chain; no one is acting any more;
	#    UNIT_MOVED, UNITS_SWAPPED -> slide; a move marked "jumped" hops, one
	#      marked "teleported" blinks; moves marked with the same
	#      "moved_together" group start at once, as one motion;
	#    UNIT_SUMMONED -> create the character, appear, the summon effect in
	#      its owner's palette;
	#    UNIT_REMOVED -> vanish, the vanish effect in the acting (else the
	#      owner's) palette, then free it;
	#    UNIT_EXHAUSTED, UNIT_REFRESHED -> lean or straighten;
	#    TOKENS_ADDED, TOKENS_REMOVED -> update the zone's or unit's tokens;
	#    ZONE_TILE_PLACED -> show the tile;
	#    HIT_PREVENTED -> the Block shatter effect, in the acting palette;
	#    HIT_ON_EMPTY_ZONE -> the empty-zone hit effect, in the acting palette;
	#    ARTIST_DAMAGED -> flash the Artist and the damage effect, in the
	#      acting palette (else the other player's: the one hitting);
	#    MASTERPIECE_CARD_PLACED, _RETURNED, MASTERPIECE_SLOTS_SWAPPED -> update
	#      the Masterpiece row, each card's face found by its Artist and card
	#      position;
	#    ARTIST_ASCENDED -> the Masterpiece completed effect over the slots it
	#      emptied ("completed_slots"), empty them; then the Artist's
	#      awakening fills the screen; then the glow and the Ascend effect
	#      (the gold column) on their standee;
	#    ARTIST_DESCENDED -> glow off and the Descend effect;
	#    shared effects take the Artist's palette where none is named.
	#    every other kind -> nothing to animate (QUIET_EVENT_MILLISECONDS).
	# 2. The banner follows questions, not events: settled from each view.
	var details: Dictionary = event.public_details
	match event.kind:
		GameEvent.Kind.CARD_PLAYED_TO_CHAIN:
			var face: Texture2D = _card_face(details["card_id"], details["player"])
			_show_chain_card(details["slot_index"], details["card_id"], details["player"])
			return _announcements.show_card_played(face, details["player"], details["slot_index"])
		GameEvent.Kind.CHAIN_SLOT_RESOLVING:
			_acting_player = details["player"]
			var point: Vector3 = _resolving_point(details)
			return _effects.play_card_effect(details["card_id"], details["effect_index"], point)
		GameEvent.Kind.CHAIN_SLOT_RESOLVED:
			_remove_chain_card(details["slot_index"])
			return BEAT_MILLISECONDS
		GameEvent.Kind.CHAIN_CLEARED:
			_card_rows.clear_chain()
			_chain_shown.clear()
			_acting_player = -1
			return BEAT_MILLISECONDS
		GameEvent.Kind.UNIT_MOVED, GameEvent.Kind.UNIT_MOVE_FAILED:
			return _move_units_together(event)
		GameEvent.Kind.UNITS_SWAPPED:
			return max(_move_unit(details["first_unit_id"], details["first_to"], false, false),
					_move_unit(details["second_unit_id"], details["second_to"], false, false))
		GameEvent.Kind.UNIT_SUMMONED:
			var unit_id: int = details["unit_id"]
			var summoned: CharacterPresentation = _add_character(unit_id, details["definition_id"], details["owner_player"])
			summoned.stand_at(_board.zone_position(details["zone"]))
			_unit_zones[unit_id] = details["zone"]
			return max(summoned.appear(), _effects.play_general_effect(GeneralVisualEffect.Kind.SUMMON_APPEAR, _board.zone_position(details["zone"]), _palette_of(details["owner_player"])))
		GameEvent.Kind.UNIT_REMOVED:
			return _remove_unit(details["unit_id"], details["zone"], _acting_or(details["owner_player"]))
		GameEvent.Kind.UNIT_EXHAUSTED, GameEvent.Kind.UNIT_REFRESHED:
			var unit_id: int = details["unit_id"]
			if not _characters.has(unit_id):
				return QUIET_EVENT_MILLISECONDS
			return _characters[unit_id].show_exhausted(event.kind == GameEvent.Kind.UNIT_EXHAUSTED)
		GameEvent.Kind.TOKENS_ADDED, GameEvent.Kind.TOKENS_REMOVED:
			var change: int = details["count"] if event.kind == GameEvent.Kind.TOKENS_ADDED else -details["count"]
			_change_tokens(details, details["token"], change)
			return BEAT_MILLISECONDS
		GameEvent.Kind.ZONE_TILE_PLACED:
			_board.show_zone_tile(details["zone"], details["tile"])
			return BEAT_MILLISECONDS
		GameEvent.Kind.HIT_PREVENTED:
			return _effects.play_general_effect(GeneralVisualEffect.Kind.BLOCK_SHATTER, _board.zone_position(details["zone"]), _palette_of(_acting_or(0)))
		GameEvent.Kind.HIT_ON_EMPTY_ZONE:
			return _effects.play_general_effect(GeneralVisualEffect.Kind.HIT_ON_EMPTY_ZONE, _board.zone_position(details["zone"]), _palette_of(_acting_or(0)))
		GameEvent.Kind.ARTIST_DAMAGED:
			var hit_point: Vector3 = _board.zone_position(details["zone"])
			var flash: int = 0
			var artist_unit: int = _artist_unit_of(details["player"])
			if _characters.has(artist_unit):
				flash = _characters[artist_unit].flash_hit()
			var hitting_player: int = _acting_or(1 - details["player"])
			return max(flash, _effects.play_general_effect(GeneralVisualEffect.Kind.DAMAGE_HIT, hit_point, _palette_of(hitting_player)))
		GameEvent.Kind.MASTERPIECE_CARD_PLACED:
			_show_masterpiece_slot(details["slot"], details["player"], details["card_position"])
			return BEAT_MILLISECONDS
		GameEvent.Kind.MASTERPIECE_CARD_RETURNED:
			_show_masterpiece_slot(details["slot"], MasterpieceZone.EMPTY, MasterpieceZone.EMPTY)
			return BEAT_MILLISECONDS
		GameEvent.Kind.MASTERPIECE_SLOTS_SWAPPED:
			var first: Array = _masterpiece_shown.get(details["first_slot"], [MasterpieceZone.EMPTY, MasterpieceZone.EMPTY])
			var second: Array = _masterpiece_shown.get(details["second_slot"], [MasterpieceZone.EMPTY, MasterpieceZone.EMPTY])
			_show_masterpiece_slot(details["first_slot"], second[0], second[1])
			_show_masterpiece_slot(details["second_slot"], first[0], first[1])
			return BEAT_MILLISECONDS
		GameEvent.Kind.ARTIST_ASCENDED:
			return _ascend(details["player"], details.get("completed_slots", []))
		GameEvent.Kind.ARTIST_DESCENDED:
			var descending_unit: int = _artist_unit_of(details["player"])
			if not _characters.has(descending_unit):
				return QUIET_EVENT_MILLISECONDS
			_characters[descending_unit].show_ascended(false)
			return _effects.play_general_effect(GeneralVisualEffect.Kind.DESCEND, _characters[descending_unit].position, _palette_of(details["player"]))
	return QUIET_EVENT_MILLISECONDS


func _read_artists(view: GameView) -> void:
	# Plain-English implementation:
	# 1. Remember each player's Artist from the view.
	for player: Dictionary in view.visible_state["players"]:
		_artist_of_player[player["player_index"]] = player["artist_id"]


func _visuals_of(player: int) -> ArtistVisuals:
	# Plain-English implementation:
	# 1. Return the visuals of the player's Artist.
	return _visuals.artist_visuals(_artist_of_player.get(player, &""))


func _palette_of(player: int) -> EffectPalette:
	# Plain-English implementation:
	# 1. The effect palette of the player's Artist, or null without visuals.
	var visuals: ArtistVisuals = _visuals_of(player)
	return null if visuals == null else visuals.effect_palette


func _acting_or(fallback_player: int) -> int:
	# Plain-English implementation:
	# 1. The acting player when a chain slot is resolving; else the fallback.
	return _acting_player if _acting_player >= 0 else fallback_player


func _add_character(unit_id: int, definition_id: StringName, owner_player: int) -> CharacterPresentation:
	# Plain-English implementation:
	# 1. Free any character already kept for that unit id.
	# 2. Make the unit's presentation through the factory, add it to the
	#    character parent, and keep it by unit id.
	# A unit id already on screen (never expected) would otherwise leave its
	# old character behind for good.
	if _characters.has(unit_id):
		_characters[unit_id].queue_free()
	var character: CharacterPresentation = _character_factory.create(definition_id, _artist_of_player.get(owner_player, &""))
	_character_parent.add_child(character)
	_characters[unit_id] = character
	return character


func _move_unit(unit_id: int, zone: Vector2i, jumped: bool, teleported: bool) -> int:
	# Plain-English implementation:
	# 1. Do nothing for a unit not on screen.
	# 2. Blink there if it teleported, hop if it jumped, slide otherwise;
	#    remember its zone. Return the motion's time.
	if not _characters.has(unit_id):
		return QUIET_EVENT_MILLISECONDS
	_unit_zones[unit_id] = zone
	var point: Vector3 = _board.zone_position(zone)
	if teleported:
		return _characters[unit_id].blink_to(point)
	if jumped:
		return _characters[unit_id].hop_to(point)
	return _characters[unit_id].slide_to(point)


## Starts a move and, when it belongs to a group of units moved together,
## every queued move of the same group right after it, so the whole line slides
## at once instead of one unit after another (into zones not yet vacated).
func _move_units_together(event: GameEvent) -> int:
	# Plain-English implementation:
	# 1. Start this move (a failed move doesn't move anything).
	# 2. While the next queued event is a move or failed move of the same
	#    "moved_together" group, take it and start it too.
	# 3. Return the longest of their times.
	var group: int = event.public_details.get("moved_together", 0)
	var longest: int = _start_move(event)
	while group != 0 and not _queued_events.is_empty() \
			and _queued_events[0].kind in [GameEvent.Kind.UNIT_MOVED, GameEvent.Kind.UNIT_MOVE_FAILED] \
			and _queued_events[0].public_details.get("moved_together", 0) == group:
		longest = max(longest, _start_move(_queued_events.pop_front()))
	return longest


func _start_move(event: GameEvent) -> int:
	# Plain-English implementation:
	# 1. A failed move takes no time; a move starts its unit's motion.
	if event.kind == GameEvent.Kind.UNIT_MOVE_FAILED:
		return QUIET_EVENT_MILLISECONDS
	var details: Dictionary = event.public_details
	return _move_unit(details["unit_id"], details["to"], details.get("jumped", false), details.get("teleported", false))


func _remove_unit(unit_id: int, zone: Vector2i, acting_player: int) -> int:
	# Plain-English implementation:
	# 1. Start the vanish effect at the zone, in the acting player's palette.
	# 2. If the unit is on screen, start it vanishing, move it to the
	#    vanishing list (freed in advance() when done) and forget it.
	# 3. Return the longer of the two times.
	var effect_time: int = _effects.play_general_effect(GeneralVisualEffect.Kind.SUMMON_VANISH, _board.zone_position(zone), _palette_of(acting_player))
	if not _characters.has(unit_id):
		return effect_time
	var character: CharacterPresentation = _characters[unit_id]
	var vanish_time: int = character.vanish()
	_vanishing.append(character)
	_vanishing_milliseconds.append(vanish_time)
	_characters.erase(unit_id)
	_unit_zones.erase(unit_id)
	_unit_tokens.erase(unit_id)
	return max(effect_time, vanish_time)


func _change_tokens(details: Dictionary, token: StringName, change: int) -> void:
	# Plain-English implementation:
	# 1. For tokens on a unit on screen: add the change to the unit's shown
	#    count of that token (dropping it at zero) and show the result on the
	#    character.
	# 2. For tokens in a zone: do the same with the zone's shown tokens.
	if details.has("unit_id"):
		var unit_id: int = details["unit_id"]
		var tokens: Dictionary[StringName, int] = {}
		tokens.assign(_unit_tokens.get(unit_id, {}))
		if not _characters.has(unit_id):
			return
		tokens[token] = tokens.get(token, 0) + change
		if tokens[token] <= 0:
			tokens.erase(token)
		_unit_tokens[unit_id] = tokens
		_characters[unit_id].show_tokens(tokens)
		return
	var zone: Vector2i = details["zone"]
	var zone_tokens: Dictionary[StringName, int] = _board.zone_tokens_shown(zone)
	zone_tokens[token] = zone_tokens.get(token, 0) + change
	if zone_tokens[token] <= 0:
		zone_tokens.erase(token)
	_board.show_zone_tokens(zone, zone_tokens)


func _ascend(player: int, completed_slots: Array) -> int:
	# Plain-English implementation:
	# 1. Play the Masterpiece completed effect over the middle of the slots
	#    the mural left, in the Artist's palette, and empty those slots.
	# 2. Queue the follow-ups: the Artist's awakening on the whole screen;
	#    then, once the flash has returned to the table, the Ascend effect
	#    on their standee (gold gathering in, their signature in gold on the
	#    board, a burst upward); and once the gold has gathered, the standee
	#    itself flashing with a gold rim and rising.
	# 3. Return the Masterpiece effect's time (0 without one).
	var longest: int = 0
	if not completed_slots.is_empty():
		var middle: Vector3 = Vector3.ZERO
		for slot: int in completed_slots:
			middle += _card_rows.masterpiece_slot_position(slot)
			_show_masterpiece_slot(slot, MasterpieceZone.EMPTY, MasterpieceZone.EMPTY)
		longest = _effects.play_general_effect(GeneralVisualEffect.Kind.MASTERPIECE_COMPLETED, middle / completed_slots.size(), _palette_of(player))
	_follow_ups.append(_awaken.bind(player))
	_follow_ups.append(_play_ascend_effect.bind(player))
	_follow_ups.append(_show_standee_ascended.bind(player))
	return longest


func _awaken(player: int) -> int:
	# Plain-English implementation:
	# 1. Play the Ascension presentation for the player's Artist; return its
	#    time (nothing without visuals, or when it has nothing to show).
	var visuals: ArtistVisuals = _visuals_of(player)
	if visuals == null:
		return QUIET_EVENT_MILLISECONDS
	return _ascension.play(visuals)


func _play_ascend_effect(player: int) -> int:
	# Plain-English implementation:
	# 1. If the player's Artist is on screen, play the Ascend effect on them
	#    in their palette, and hold only while the gold gathers (the rest
	#    plays on under the standee's own rise).
	var artist_unit: int = _artist_unit_of(player)
	if not _characters.has(artist_unit):
		return QUIET_EVENT_MILLISECONDS
	var effect_time: int = _effects.play_general_effect(GeneralVisualEffect.Kind.ASCEND, _characters[artist_unit].position, _palette_of(player))
	return mini(effect_time, ASCEND_GATHER_MILLISECONDS)


func _show_standee_ascended(player: int) -> int:
	# Plain-English implementation:
	# 1. If the player's Artist is on screen, show them Ascended (the rim
	#    flash and the rise); return its time.
	var artist_unit: int = _artist_unit_of(player)
	if not _characters.has(artist_unit):
		return QUIET_EVENT_MILLISECONDS
	return _characters[artist_unit].show_ascended(true)


func _artist_unit_of(player: int) -> int:
	# Plain-English implementation:
	# 1. Return the unit id of the player's Artist in the latest view given, or
	#    -1 when it isn't on the board.
	if _latest_view == null:
		return -1
	var units: Dictionary = _latest_view.visible_state["units"]
	for unit_id: int in units:
		if units[unit_id]["owner_player"] == player and units[unit_id]["kind"] == Unit.Kind.ARTIST:
			return unit_id
	return -1


func _resolving_point(details: Dictionary) -> Vector3:
	# Plain-English implementation:
	# 1. The slot's target zone if it has one; else the zone of the unit it
	#    came from; else its owner's Artist; else the middle of the board.
	if details["has_target_zone"]:
		return _board.zone_position(details["target_zone"])
	if _unit_zones.has(details["unit_id"]):
		return _board.zone_position(_unit_zones[details["unit_id"]])
	var artist_unit: int = _artist_unit_of(details["player"])
	if _unit_zones.has(artist_unit):
		return _board.zone_position(_unit_zones[artist_unit])
	return Vector3.ZERO


func _card_face(card_id: StringName, owner_player: int) -> Texture2D:
	# Plain-English implementation:
	# 1. The card's face from its owner's Artist's visuals; the card back when
	#    the table can't see which card it is (a blank id) or the face is
	#    missing.
	var visuals: ArtistVisuals = _visuals_of(owner_player)
	if visuals == null:
		return null
	return visuals.card_faces.get(card_id, visuals.card_back)


func _show_chain_card(slot_number: int, card_id: StringName, owner_player: int) -> void:
	# Plain-English implementation:
	# 1. Show the card's face (or back) in the chain slot, edged in its
	#    owner's colour, and remember which card it shows.
	var visuals: ArtistVisuals = _visuals_of(owner_player)
	_card_rows.show_chain_card(slot_number, _card_face(card_id, owner_player), owner_player, Color.WHITE if visuals == null else visuals.colour)
	_chain_shown[slot_number] = [owner_player, card_id]


func _remove_chain_card(slot_number: int) -> void:
	# Plain-English implementation:
	# 1. Take the card off the chain slot and forget what it showed.
	_card_rows.remove_chain_card(slot_number)
	_chain_shown.erase(slot_number)


func _show_masterpiece_slot(slot: int, owner_player: int, card_position: int) -> void:
	# Plain-English implementation:
	# 1. Do nothing when the slot already shows that owner's card.
	# 2. Empty the slot for EMPTY; otherwise show the owner's Masterpiece face
	#    for that card position, edged in their colour. Remember what it shows.
	var wanted: Array = [owner_player, card_position]
	if _masterpiece_shown.get(slot, [MasterpieceZone.EMPTY, MasterpieceZone.EMPTY]) == wanted:
		return
	_masterpiece_shown[slot] = wanted
	if owner_player == MasterpieceZone.EMPTY:
		_card_rows.show_masterpiece_card(slot, null, owner_player, Color.WHITE)
		return
	var visuals: ArtistVisuals = _visuals_of(owner_player)
	if visuals == null:
		push_error("No visuals for player %d's Artist." % owner_player)
		return
	var face: Texture2D = visuals.masterpiece_faces.get(card_position, visuals.card_back)
	_card_rows.show_masterpiece_card(slot, face, owner_player, visuals.colour)
