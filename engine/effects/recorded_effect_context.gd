class_name RecordedEffectContext
extends EffectContext

## The EffectContext used for one run of one resolution. Choices replay recorded
## answers in order; the first unanswered choice stops the run. There is one
## answer list per resolution, and every choice made during the run consumes the
## next answer in the order the choices happen, whether the effect itself asks or
## a trigger nested inside it does; a nested trigger has no list of its own. What happened
## before it stays; after it every action does nothing and choices return
## stand-ins. Actions change only the private working state and record events.
## After each action that changes the board, passive triggers it fires resolve
## immediately, nested in this same run.

var _record: ResolutionRecord
var _working_state: GameState
var _answers: Array[int]
var _catalog: CardCatalog
var _damage_rules: DamageRules
var _masterpiece_rules: MasterpieceRules
var _next_answer_index: int
var _stopped_on_choice: PendingChoice
var _events: Array[GameEvent]


func _init(
		record: ResolutionRecord,
		working_state: GameState,
		answers: Array[int],
		catalog: CardCatalog,
		damage_rules: DamageRules,
		masterpiece_rules: MasterpieceRules) -> void:
	_record = record
	_working_state = working_state
	_answers = answers
	_catalog = catalog
	_damage_rules = damage_rules
	_masterpiece_rules = masterpiece_rules


## The question this run stopped on, or null when it ran to the end.
func stopped_on_choice() -> PendingChoice:
	return _stopped_on_choice


## Every event this run produced, in order, including those earlier runs reported.
func produced_events() -> Array[GameEvent]:
	return _events


func controlling_player() -> int:
	# Plain-English implementation:
	# 1. Return _record.controlling_player (set when the record was opened: the
	#    chain slot's owner, or the Artist whose setup or trigger this is).
	assert(false, "not implemented: step 1.4")
	return 0


func source_unit_id() -> int:
	# Plain-English implementation:
	# 1. Return _record.source.unit_id.
	assert(false, "not implemented: step 1.4")
	return 0


func chain_target_zone() -> Vector2i:
	# Plain-English implementation:
	# 1. Read target_zone from the chain slot at _record.chain_slot_index in the
	#    working state (read at resolution, so a moved target is missed).
	assert(false, "not implemented: step 1.4")
	return Vector2i.ZERO


func chain_direction() -> Direction.Kind:
	# Plain-English implementation:
	# 1. Read direction from the chain slot at _record.chain_slot_index.
	assert(false, "not implemented: step 1.4")
	return Direction.Kind.TOWARD_PLAYER_TWO


func unit(unit_id: int) -> Unit:
	# Plain-English implementation:
	# 1. Return a copy (Unit.from_dict(to_dict())) of the unit, or null if it is
	#    not on the board.
	assert(false, "not implemented: step 1.4")
	return null


func units() -> Array[Unit]:
	# Plain-English implementation:
	# 1. Return copies of every unit on the board, sorted by unit id.
	assert(false, "not implemented: step 1.4")
	return []


func unit_in_zone(zone: Vector2i) -> int:
	# Plain-English implementation:
	# 1. Return the id of the unit whose zone equals `zone`, or -1.
	assert(false, "not implemented: step 1.4")
	return -1


func zone_token_count(zone: Vector2i, token: StringName) -> int:
	# Plain-English implementation:
	# 1. Return board.zone_tokens[zone][token], or 0 when absent.
	assert(false, "not implemented: step 1.4")
	return 0


func board() -> Board:
	# Plain-English implementation:
	# 1. Return a copy of the working state's board.
	assert(false, "not implemented: step 1.4")
	return null


func set_chain_target_zone(zone: Vector2i) -> void:
	# Plain-English implementation:
	# 1. Do nothing if the run has stopped.
	# 2. Set has_target_zone and target_zone on the chain slot being paid for.
	assert(false, "not implemented: step 1.3")


func set_chain_direction(direction: Direction.Kind) -> void:
	# Plain-English implementation:
	# 1. Do nothing if the run has stopped.
	# 2. Set has_direction and direction on the chain slot being paid for.
	assert(false, "not implemented: step 1.3")


func choose_zone(player: int, zones: Array[Vector2i], prompt: String) -> Vector2i:
	# Plain-English implementation (the pattern every choose_* follows):
	# 1. Build the options from `zones` in the given order, each with value
	#    {"zone": zone} and a readable description.
	# 2. If the run has already stopped, return the first zone (a stand-in).
	# 3. If a recorded answer remains, take it, advance _next_answer_index, and
	#    return the zone at that option index.
	# 4. Otherwise create the PendingChoice (CHOOSE_ZONE, answering `player`,
	#    a fresh choice_id from the working state's choices_asked), remember it in
	#    _stopped_on_choice, and return the first zone as a stand-in.
	assert(false, "not implemented: step 1.4")
	return Vector2i.ZERO


func choose_unit(player: int, unit_ids: Array[int], prompt: String) -> int:
	# Plain-English implementation:
	# 1. Same pattern as choose_zone, with options {"unit_id": id} and kind
	#    CHOOSE_UNIT.
	assert(false, "not implemented: step 1.4")
	return -1


func choose_direction(player: int, prompt: String) -> Direction.Kind:
	# Plain-English implementation:
	# 1. Same pattern, offering Direction.all_in_order() (blocked directions
	#    included, so a player may fail an effect on purpose) as CHOOSE_DIRECTION.
	assert(false, "not implemented: step 1.4")
	return Direction.Kind.TOWARD_PLAYER_TWO


func choose_number(player: int, numbers: Array[int], prompt: String) -> int:
	# Plain-English implementation:
	# 1. Same pattern, with options {"number": n} and kind CHOOSE_NUMBER.
	assert(false, "not implemented: step 1.4")
	return 0


func choose_yes_or_no(player: int, prompt: String) -> bool:
	# Plain-English implementation:
	# 1. Same pattern with two options, Yes then No, kind CHOOSE_YES_OR_NO.
	assert(false, "not implemented: step 1.4")
	return false


func pick_one_or_done(player: int, candidates: Array[Dictionary], prompt: String) -> Dictionary:
	# Plain-English implementation:
	# 1. Same pattern with the candidates in order followed by a final "Done"
	#    option, kind PICK_ONE_OR_DONE. Returns {} for Done.
	assert(false, "not implemented: step 1.4")
	return {}


func move_unit(unit_id: int, direction: Direction.Kind, spaces: int) -> bool:
	# Plain-English implementation:
	# 1. Do nothing (return false) if the run has stopped or the unit is gone.
	# 2. Step one zone at a time up to `spaces`. Before each step, stop if the
	#    next zone is off the board or occupied (rulebook: the move fails there),
	#    recording UNIT_MOVE_FAILED when no step was taken at all.
	# 3. Record a UNIT_MOVED event for every step (from, to), then run the
	#    triggers that event fires before taking the next step.
	# 4. Return true if at least one step was taken.
	assert(false, "not implemented: step 1.4")
	return false


func jump_unit(unit_id: int, direction: Direction.Kind) -> bool:
	# Plain-English implementation:
	# 1. Do nothing if stopped or the unit is gone.
	# 2. Walk zones in `direction` from the unit; skip occupied zones; land on
	#    the first empty zone (rulebook). If the board edge comes first, fail.
	# 3. Record UNIT_MOVED with from, to and the skipped zones (later cards need
	#    them), then run triggers.
	assert(false, "not implemented: step 1.4")
	return false


func swap_units(first_unit_id: int, second_unit_id: int) -> bool:
	# Plain-English implementation:
	# 1. Do nothing if stopped or either unit is gone.
	# 2. Exchange the two units' zones; riding tokens stay on their units.
	# 3. Record UNITS_SWAPPED, then run triggers for each unit entering its new
	#    zone (swapping counts as entering, rulebook).
	assert(false, "not implemented: step 1.4")
	return false


func teleport_unit(unit_id: int, zone: Vector2i) -> bool:
	# Plain-English implementation:
	# 1. Do nothing if stopped, the unit is gone, the zone is off the board or
	#    occupied.
	# 2. Set the unit's zone, record UNIT_MOVED, run triggers.
	assert(false, "not implemented: step 1.4")
	return false


func summon_unit(owner_player: int, definition_id: StringName, zone: Vector2i) -> int:
	# Plain-English implementation:
	# 1. Return -1 if stopped, the zone is off the board or occupied, or the
	#    owner's Artist has no unused unit of this definition left in its pool.
	# 2. Create a refreshed Unit with the next unit id, record UNIT_SUMMONED.
	#    Summoning is not entering a zone, so no enter triggers run (rulebook).
	assert(false, "not implemented: step 1.4")
	return -1


func remove_unit(unit_id: int) -> bool:
	# Plain-English implementation:
	# 1. Do nothing if stopped or the unit is gone.
	# 2. Remove it from the board; its riding tokens return to their owners'
	#    pools; the summon returns to its owner's pool (rulebook). Record
	#    UNIT_REMOVED and run triggers.
	assert(false, "not implemented: step 1.4")
	return false


func damage_zones(zones: Array[Vector2i]) -> void:
	# Plain-English implementation:
	# 1. Do nothing if stopped.
	# 2. For each zone in order, hand one DamageHit (attacking player = the
	#    controlling player) to the damage rules, collecting their events.
	# 3. The damage rules check for the end of the game only after this whole
	#    call, so hits that finish both Artists produce a tie.
	assert(false, "not implemented: step 1.5")


func add_tokens_to_unit(unit_id: int, token: StringName, count: int) -> bool:
	# Plain-English implementation:
	# 1. Do nothing if stopped or the unit is gone.
	# 2. Add up to `count`, limited by how many the owner has left in their pool
	#    (rulebook: you cannot place more tokens than you own); record
	#    TOKENS_ADDED; run triggers. Return true if any were added.
	assert(false, "not implemented: step 1.4")
	return false


func remove_tokens_from_unit(unit_id: int, token: StringName, count: int) -> bool:
	# Plain-English implementation:
	# 1. Remove up to `count` (never below zero); removed tokens return to their
	#    owner's pool; record TOKENS_REMOVED; run triggers.
	assert(false, "not implemented: step 1.4")
	return false


func add_tokens_to_zone(zone: Vector2i, token: StringName, count: int) -> bool:
	# Plain-English implementation:
	# 1. Same as add_tokens_to_unit, but on the board's zone tokens; fails off
	#    the board. Tokens never make a zone occupied (rulebook).
	assert(false, "not implemented: step 1.4")
	return false


func remove_tokens_from_zone(zone: Vector2i, token: StringName, count: int) -> bool:
	# Plain-English implementation:
	# 1. Same as remove_tokens_from_unit, on the zone.
	assert(false, "not implemented: step 1.4")
	return false


func place_zone_tile(zone: Vector2i, tile: StringName) -> bool:
	# Plain-English implementation:
	# 1. Fail if stopped, off the board, or the zone already has a tile (rulebook:
	#    one tile per zone). Otherwise place it and record ZONE_TILE_PLACED.
	assert(false, "not implemented: step 1.4")
	return false


func draw_cards(player: int, count: int) -> int:
	# Plain-English implementation:
	# 1. Do nothing if stopped.
	# 2. Repeat `count` times: if the hand is at the limit (6), record
	#    DRAW_FAILED_HAND_FULL and stop; if the deck is empty and the Artist has a
	#    deck, the player loses immediately; otherwise move the top card to the
	#    hand and record CARD_DRAWN (the card id visible only to that player).
	# 3. Return how many cards were drawn.
	assert(false, "not implemented: step 1.4")
	return 0


func discard_card(player: int, card_id: StringName) -> bool:
	# Plain-English implementation:
	# 1. Move one copy of card_id from the hand to the discard pile, if present.
	assert(false, "not implemented: step 1.4")
	return false


func exhaust_unit(unit_id: int) -> bool:
	# Plain-English implementation:
	# 1. Fail if stopped, gone, or already exhausted (rulebook). Otherwise set
	#    is_exhausted and record UNIT_EXHAUSTED.
	assert(false, "not implemented: step 1.4")
	return false


func refresh_unit(unit_id: int) -> bool:
	# Plain-English implementation:
	# 1. Fail if stopped, gone, or already refreshed (rulebook). Otherwise clear
	#    is_exhausted and record UNIT_REFRESHED.
	assert(false, "not implemented: step 1.4")
	return false


func progress_masterpiece(player: int) -> void:
	# Plain-English implementation:
	# 1. Do nothing if stopped.
	# 2. Ask the Masterpiece rules for the progress question for `player`, answer
	#    it through the same recorded-answer pattern as the choose_* functions,
	#    and apply the chosen progress.
	assert(false, "not implemented: step 1.5")


func end_turn() -> void:
	# Plain-English implementation:
	# 1. Do nothing if stopped.
	# 2. Mark the working state so that, once this resolution finishes, the
	#    phase rules skip straight to the End phase (Sheathing Respite).
	assert(false, "not implemented: step 1.4")
