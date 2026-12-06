class_name RecordedEffectContext
extends EffectRunContext

## The EffectContext used for one run of one resolution. Choices replay recorded
## answers in order; the first unanswered choice stops the run. There is one
## answer list per resolution, and every choice made during the run consumes the
## next answer in the order the choices happen, whether the effect itself asks or
## a trigger nested inside it does; a nested trigger has no list of its own. What
## happened before the stop stays; after it every action does nothing and choices
## return stand-ins. Actions change only the private working state and record
## events. After each event, the passive triggers it fires resolve immediately,
## nested in this same run.

## Returned by _ask when there is no answer to use: the run has stopped, or it
## stops on this question.
const NO_ANSWER: int = -1
const NO_UNIT_IN_ZONE: int = -1
## A trigger that keeps firing itself is a card bug. Deeper triggers are skipped
## with an error instead of recursing until the table crashes (asserts vanish
## from exported builds).
const MAXIMUM_TRIGGER_DEPTH: int = 16
const NO_CHAIN_SLOT: int = -1

var _record: ResolutionRecord
var _working_state: GameState
var _answers: Array[int]
var _catalog: CardCatalog
var _damage_rules: DamageRules
var _masterpiece_rules: MasterpieceRules
var _deck_rules: DeckRules
var _next_answer_index: int
var _stopped_on_choice: PendingChoice
var _found_replay_mismatch: bool
var _events: Array[GameEvent]
var _asked_choice_fingerprints: Array[String]
## Who is resolving right now: the record's controller first, then one entry per
## nested trigger, innermost last.
var _controlling_players: Array[int]
var _source_unit_ids: Array[int]
var _chain_slot_indexes: Array[int]
## Set once a trigger tried to nest deeper than MAXIMUM_TRIGGER_DEPTH.
var _found_runaway_trigger: bool


func _init(
		record: ResolutionRecord,
		working_state: GameState,
		answers: Array[int],
		catalog: CardCatalog,
		damage_rules: DamageRules,
		masterpiece_rules: MasterpieceRules,
		deck_rules: DeckRules) -> void:
	_record = record
	_working_state = working_state
	_answers = answers
	_catalog = catalog
	_damage_rules = damage_rules
	_masterpiece_rules = masterpiece_rules
	_deck_rules = deck_rules
	_controlling_players.append(record.controlling_player)
	_source_unit_ids.append(record.source.unit_id)
	_chain_slot_indexes.append(record.chain_slot_index)


# --- What the runner reads afterwards ---

func stopped_on_choice() -> PendingChoice:
	return _stopped_on_choice


func produced_events() -> Array[GameEvent]:
	return _events


func asked_choice_fingerprints() -> Array[String]:
	return _asked_choice_fingerprints


## Read once the behaviour has returned. A run that ends having asked fewer
## questions than were recorded took a different path; that also covers answers
## left unused, since every answered question has a recorded fingerprint.
func found_replay_mismatch() -> bool:
	if _found_replay_mismatch:
		return true
	if _stopped_on_choice != null:
		return false
	return _asked_choice_fingerprints.size() < _record.asked_choice_fingerprints.size()


# --- Who and what this resolution is about ---

func controlling_player() -> int:
	return _controlling_players.back()


func source_unit_id() -> int:
	return _source_unit_ids.back()


func chain_target_zone() -> Vector2i:
	var slot: ChainSlot = _resolving_chain_slot()
	assert(slot.has_target_zone, "Chain slot %d has no target zone." % slot.index)
	return slot.target_zone


func chain_direction() -> Direction.Kind:
	var slot: ChainSlot = _resolving_chain_slot()
	assert(slot.has_direction, "Chain slot %d has no direction." % slot.index)
	return slot.direction


func triggering_event() -> GameEvent:
	# Plain-English implementation:
	# 1. Keep a stack of the events that fired the nested triggers now
	#    resolving, pushed and popped with the controlling player.
	# 2. Return a copy of the innermost one, or null when no trigger is
	#    resolving (a top-level RESOLVING_TRIGGER record's event is stored on
	#    the record, so the re-run sees the same event).
	assert(false, "not implemented: step 2.2")
	return null


# --- Reading the board ---

func unit(unit_id: int) -> Unit:
	if not _working_state.units.has(unit_id):
		return null
	return Unit.from_dict(_working_state.units[unit_id].to_dict())


func units() -> Array[Unit]:
	var copies: Array[Unit] = []
	for unit_id: int in KeyOrder.sorted_keys(_working_state.units):
		copies.append(Unit.from_dict(_working_state.units[unit_id].to_dict()))
	return copies


func unit_in_zone(zone: Vector2i) -> int:
	for unit_id: int in _working_state.units:
		if _working_state.units[unit_id].zone == zone:
			return unit_id
	return NO_UNIT_IN_ZONE


func zone_token_count(zone: Vector2i, token: StringName) -> int:
	if not _working_state.board.zone_tokens.has(zone):
		return 0
	return _working_state.board.zone_tokens[zone].get(token, 0)


func board() -> Board:
	return Board.from_dict(_working_state.board.to_dict())


func hand(player: int) -> Array[StringName]:
	# Plain-English implementation:
	# 1. Return a copy of the player's hand, in hand order.
	assert(false, "not implemented: step 2.2")
	return []


# --- Recording choices made while paying a cost ---

func set_chain_target_zone(zone: Vector2i) -> void:
	if _has_stopped():
		return
	var slot: ChainSlot = _resolving_chain_slot()
	slot.has_target_zone = true
	slot.target_zone = zone


func set_chain_direction(direction: Direction.Kind) -> void:
	if _has_stopped():
		return
	var slot: ChainSlot = _resolving_chain_slot()
	slot.has_direction = true
	slot.direction = direction


# --- Asking a player ---
# Stand-ins after a stop are chosen so card code ends quickly: the first option,
# "no", and "done" (which ends any pick-one-or-done loop).

func choose_zone(player: int, zones: Array[Vector2i], prompt: String) -> Vector2i:
	var options: Array[ChoiceOption] = []
	for zone: Vector2i in zones:
		options.append(_option({"zone": zone}, "Zone (%d, %d)" % [zone.x, zone.y]))
	var picked: int = _ask(player, PendingChoice.Kind.CHOOSE_ZONE, prompt, options)
	return zones[0] if picked == NO_ANSWER else zones[picked]


func choose_unit(player: int, unit_ids: Array[int], prompt: String) -> int:
	var options: Array[ChoiceOption] = []
	for unit_id: int in unit_ids:
		options.append(_option({"unit_id": unit_id}, "Unit %d" % unit_id))
	var picked: int = _ask(player, PendingChoice.Kind.CHOOSE_UNIT, prompt, options)
	return unit_ids[0] if picked == NO_ANSWER else unit_ids[picked]


func choose_direction(player: int, prompt: String) -> Direction.Kind:
	var directions: Array[Direction.Kind] = Direction.all_in_order()
	var options: Array[ChoiceOption] = []
	for direction: Direction.Kind in directions:
		options.append(_option({"direction": direction}, Direction.Kind.keys()[direction].capitalize()))
	var picked: int = _ask(player, PendingChoice.Kind.CHOOSE_DIRECTION, prompt, options)
	return directions[0] if picked == NO_ANSWER else directions[picked]


func choose_direction_among(player: int, directions: Array[Direction.Kind], prompt: String) -> Direction.Kind:
	# Plain-English implementation:
	# 1. Same pattern as choose_direction, offering only `directions`, sorted
	#    into Direction order; assert there is at least one.
	assert(false, "not implemented: step 2.2")
	return Direction.Kind.TOWARD_PLAYER_TWO


func choose_card(player: int, card_ids: Array[StringName], prompt: String) -> StringName:
	# Plain-English implementation:
	# 1. Same pattern as choose_zone, with options {"card_id": id} in the order
	#    given and kind CHOOSE_CARD. The view already hides a question's options
	#    from everyone but the answering player.
	assert(false, "not implemented: step 2.2")
	return &""


func choose_number(player: int, numbers: Array[int], prompt: String) -> int:
	var options: Array[ChoiceOption] = []
	for number: int in numbers:
		options.append(_option({"number": number}, str(number)))
	var picked: int = _ask(player, PendingChoice.Kind.CHOOSE_NUMBER, prompt, options)
	return numbers[0] if picked == NO_ANSWER else numbers[picked]


func choose_yes_or_no(player: int, prompt: String) -> bool:
	var options: Array[ChoiceOption] = [_option({"yes": true}, "Yes"), _option({"yes": false}, "No")]
	var picked: int = _ask(player, PendingChoice.Kind.CHOOSE_YES_OR_NO, prompt, options)
	return picked == 0


func pick_one_or_done(player: int, candidates: Array[Dictionary], prompt: String) -> Dictionary:
	var options: Array[ChoiceOption] = []
	for candidate: Dictionary in candidates:
		options.append(_option(candidate, str(candidate)))
	options.append(_option({"done": true}, "Done"))
	var picked: int = _ask(player, PendingChoice.Kind.PICK_ONE_OR_DONE, prompt, options)
	if picked == NO_ANSWER or picked == candidates.size():
		return {}
	return candidates[picked].duplicate(true)


# --- Randomness ---

func random_integer_below(limit: int) -> int:
	if _has_stopped():
		return 0
	return _working_state.random_number_generator.next_integer_below(limit)


# --- Acting on the game ---

func move_unit(unit_id: int, direction: Direction.Kind, spaces: int) -> bool:
	if _has_stopped() or not _working_state.units.has(unit_id):
		return false
	assert(spaces >= 1, "A move needs at least 1 space.")
	var starting_zone: Vector2i = _working_state.units[unit_id].zone
	var no_skipped_zones: Array[Vector2i] = []
	var steps_taken: int = 0
	# One space at a time, going as far as it can (ruling R16), so a trigger fired
	# by entering a zone part way resolves before the next step.
	while steps_taken < spaces and not _has_stopped() and _working_state.units.has(unit_id):
		var moving: Unit = _working_state.units[unit_id]
		var from_zone: Vector2i = moving.zone
		var to_zone: Vector2i = _working_state.board.zone_beyond(from_zone, direction)
		if not _working_state.board.contains_zone(to_zone) or unit_in_zone(to_zone) != NO_UNIT_IN_ZONE:
			break
		moving.zone = to_zone
		steps_taken += 1
		_record_event(GameEvent.Kind.UNIT_MOVED, {"unit_id": unit_id, "from": from_zone, "to": to_zone, "skipped_zones": no_skipped_zones.duplicate()})
	if steps_taken == 0:
		_record_event(GameEvent.Kind.UNIT_MOVE_FAILED, {"unit_id": unit_id, "from": starting_zone, "direction": direction})
	return steps_taken > 0


func jump_unit(unit_id: int, direction: Direction.Kind) -> bool:
	if _has_stopped() or not _working_state.units.has(unit_id):
		return false
	var jumping: Unit = _working_state.units[unit_id]
	var from_zone: Vector2i = jumping.zone
	var skipped_zones: Array[Vector2i] = []
	var landing_zone: Vector2i = _working_state.board.zone_beyond(from_zone, direction)
	while _working_state.board.contains_zone(landing_zone) and unit_in_zone(landing_zone) != NO_UNIT_IN_ZONE:
		skipped_zones.append(landing_zone)
		landing_zone = _working_state.board.zone_beyond(landing_zone, direction)
	if not _working_state.board.contains_zone(landing_zone):
		_record_event(GameEvent.Kind.UNIT_MOVE_FAILED, {"unit_id": unit_id, "from": from_zone, "direction": direction})
		return false
	jumping.zone = landing_zone
	_record_event(GameEvent.Kind.UNIT_MOVED, {"unit_id": unit_id, "from": from_zone, "to": landing_zone, "skipped_zones": skipped_zones})
	return true


func move_units_together(unit_ids: Array[int], direction: Direction.Kind) -> Array[int]:
	# Plain-English implementation (ruling R31, open; this is the proposed
	# reading):
	# 1. Do nothing if stopped; ignore ids not on the board.
	# 2. Work out which units can move: a unit can if the zone beyond it is on
	#    the board and is empty or held by another unit in the list that can
	#    itself move (checked from the front of each line backwards).
	# 3. Move all of those at once, then record one UNIT_MOVED per unit, in
	#    unit-id order, and only then run the triggers those events fire.
	# 4. Units that couldn't move record UNIT_MOVE_FAILED. Return the moved ids.
	assert(false, "not implemented: step 2.2")
	return []


func teleport_unit_through(unit_id: int, zone: Vector2i) -> bool:
	# Plain-English implementation:
	# 1. Fail if stopped, the unit is gone, `zone` is off the board, occupied,
	#    or not in the unit's row or column.
	# 2. Move the unit straight there; record UNIT_MOVED with skipped_zones set
	#    to every zone strictly between (whatever stands in them) and
	#    "teleported": true, so entered_zones() reports only the destination
	#    (ruling R24). Then run triggers.
	assert(false, "not implemented: step 2.2")
	return false


func swap_units(first_unit_id: int, second_unit_id: int) -> bool:
	if _has_stopped() or first_unit_id == second_unit_id:
		return false
	if not _working_state.units.has(first_unit_id) or not _working_state.units.has(second_unit_id):
		return false
	var first: Unit = _working_state.units[first_unit_id]
	var second: Unit = _working_state.units[second_unit_id]
	var first_from: Vector2i = first.zone
	var second_from: Vector2i = second.zone
	first.zone = second_from
	second.zone = first_from
	_record_event(GameEvent.Kind.UNITS_SWAPPED, {
		"first_unit_id": first_unit_id,
		"first_from": first_from,
		"first_to": second_from,
		"second_unit_id": second_unit_id,
		"second_from": second_from,
		"second_to": first_from,
	})
	return true


func teleport_unit(unit_id: int, zone: Vector2i) -> bool:
	if _has_stopped() or not _working_state.units.has(unit_id):
		return false
	if not _working_state.board.contains_zone(zone) or unit_in_zone(zone) != NO_UNIT_IN_ZONE:
		return false
	var teleporting: Unit = _working_state.units[unit_id]
	var from_zone: Vector2i = teleporting.zone
	var no_skipped_zones: Array[Vector2i] = []
	teleporting.zone = zone
	_record_event(GameEvent.Kind.UNIT_MOVED, {"unit_id": unit_id, "from": from_zone, "to": zone, "skipped_zones": no_skipped_zones})
	return true


func summon_unit(owner_player: int, definition_id: StringName, zone: Vector2i) -> int:
	if _has_stopped():
		return SUMMON_FAILED
	if not _working_state.board.contains_zone(zone) or unit_in_zone(zone) != NO_UNIT_IN_ZONE:
		return SUMMON_FAILED
	if _summons_left(owner_player, definition_id) <= 0:
		return SUMMON_FAILED
	var summoned: Unit = Unit.new()
	summoned.unit_id = _working_state.next_unit_id
	summoned.owner_player = owner_player
	summoned.definition_id = definition_id
	summoned.kind = Unit.Kind.SUMMON
	summoned.zone = zone
	summoned.is_exhausted = false
	_working_state.units[summoned.unit_id] = summoned
	_working_state.next_unit_id += 1
	_record_event(GameEvent.Kind.UNIT_SUMMONED, {
		"unit_id": summoned.unit_id,
		"owner_player": owner_player,
		"definition_id": definition_id,
		"zone": zone,
	})
	return summoned.unit_id


func remove_unit(unit_id: int) -> bool:
	if _has_stopped() or not _working_state.units.has(unit_id):
		return false
	var removed: Unit = _working_state.units[unit_id]
	_working_state.units.erase(unit_id)
	# Pools are worked out from what is on the board, so the summon and its
	# riding tokens are back in their owners' pools from here on.
	_record_event(GameEvent.Kind.UNIT_REMOVED, {
		"unit_id": unit_id,
		"owner_player": removed.owner_player,
		"definition_id": removed.definition_id,
		"zone": removed.zone,
	})
	return true


func damage_zones(zones: Array[Vector2i]) -> void:
	if _has_stopped():
		return
	# Damage from one effect is simultaneous (rulebook): every hit lands, then
	# the game-end check, and only then the triggers the hits fired, which don't
	# resolve once the game is over (ruling R20).
	var hit_events: Array[GameEvent] = []
	for zone: Vector2i in zones:
		if not _working_state.board.contains_zone(zone):
			continue
		var hit: DamageHit = DamageHit.new()
		hit.zone = zone
		hit.attacking_player = controlling_player()
		hit.is_unblockable = false
		hit.is_prevented = false
		_damage_rules.resolve_hit(hit, _working_state, hit_events)
	_damage_rules.settle_game_end(_working_state, hit_events)
	_events.append_array(hit_events)
	for event: GameEvent in hit_events:
		_resolve_triggers_fired_by(event)


func add_tokens_to_unit(unit_id: int, token: StringName, count: int) -> bool:
	if _has_stopped() or not _working_state.units.has(unit_id) or count <= 0:
		return false
	var placed: int = mini(count, _tokens_left_in_pool(token))
	if placed <= 0:
		return false
	var holder: Unit = _working_state.units[unit_id]
	holder.tokens[token] = holder.tokens.get(token, 0) + placed
	_record_event(GameEvent.Kind.TOKENS_ADDED, {"unit_id": unit_id, "token": token, "count": placed})
	return true


func remove_tokens_from_unit(unit_id: int, token: StringName, count: int) -> bool:
	if _has_stopped() or not _working_state.units.has(unit_id) or count <= 0:
		return false
	var holder: Unit = _working_state.units[unit_id]
	var removed: int = mini(count, holder.tokens.get(token, 0))
	if removed <= 0:
		return false
	holder.tokens[token] = holder.tokens[token] - removed
	if holder.tokens[token] == 0:
		holder.tokens.erase(token)
	_record_event(GameEvent.Kind.TOKENS_REMOVED, {"unit_id": unit_id, "token": token, "count": removed})
	return true


func add_tokens_to_zone(zone: Vector2i, token: StringName, count: int) -> bool:
	if _has_stopped() or not _working_state.board.contains_zone(zone) or count <= 0:
		return false
	var placed: int = mini(count, _tokens_left_in_pool(token))
	if placed <= 0:
		return false
	if not _working_state.board.zone_tokens.has(zone):
		_working_state.board.zone_tokens[zone] = {}
	var tokens_in_zone: Dictionary = _working_state.board.zone_tokens[zone]
	tokens_in_zone[token] = tokens_in_zone.get(token, 0) + placed
	_record_event(GameEvent.Kind.TOKENS_ADDED, {"zone": zone, "token": token, "count": placed})
	return true


func remove_tokens_from_zone(zone: Vector2i, token: StringName, count: int) -> bool:
	if _has_stopped() or count <= 0:
		return false
	var removed: int = mini(count, zone_token_count(zone, token))
	if removed <= 0:
		return false
	var tokens_in_zone: Dictionary = _working_state.board.zone_tokens[zone]
	tokens_in_zone[token] = tokens_in_zone[token] - removed
	if tokens_in_zone[token] == 0:
		tokens_in_zone.erase(token)
	if tokens_in_zone.is_empty():
		_working_state.board.zone_tokens.erase(zone)
	_record_event(GameEvent.Kind.TOKENS_REMOVED, {"zone": zone, "token": token, "count": removed})
	return true


func place_zone_tile(zone: Vector2i, tile: StringName) -> bool:
	if _has_stopped() or not _working_state.board.contains_zone(zone):
		return false
	if _working_state.board.zone_tiles.has(zone):
		return false
	_working_state.board.zone_tiles[zone] = tile
	_record_event(GameEvent.Kind.ZONE_TILE_PLACED, {"zone": zone, "tile": tile})
	return true


func draw_cards(player: int, count: int) -> int:
	var drawn: int = 0
	while drawn < count and not _has_stopped():
		var draw_events: Array[GameEvent] = []
		var did_draw: bool = _deck_rules.draw_card(_working_state, player, draw_events)
		_record_events(draw_events)
		if not did_draw:
			break
		drawn += 1
	return drawn


func discard_card(player: int, card_id: StringName) -> bool:
	if _has_stopped():
		return false
	var discarding: PlayerState = _working_state.players[player]
	var position_in_hand: int = discarding.hand.find(card_id)
	if position_in_hand == -1:
		return false
	discarding.hand.remove_at(position_in_hand)
	discarding.discard_pile.append(card_id)
	_record_event(GameEvent.Kind.CARD_DISCARDED, {"player": player, "card_id": card_id})
	return true


func exhaust_unit(unit_id: int) -> bool:
	if _has_stopped() or not _working_state.units.has(unit_id):
		return false
	var exhausting: Unit = _working_state.units[unit_id]
	if exhausting.is_exhausted:
		return false
	exhausting.is_exhausted = true
	_record_event(GameEvent.Kind.UNIT_EXHAUSTED, {"unit_id": unit_id})
	return true


func refresh_unit(unit_id: int) -> bool:
	if _has_stopped() or not _working_state.units.has(unit_id):
		return false
	var refreshing: Unit = _working_state.units[unit_id]
	if not refreshing.is_exhausted:
		return false
	refreshing.is_exhausted = false
	_record_event(GameEvent.Kind.UNIT_REFRESHED, {"unit_id": unit_id})
	return true


func progress_masterpiece(player: int) -> void:
	if _has_stopped():
		return
	var question: PendingChoice = _masterpiece_rules.progress_question(_working_state, player)
	if question == null:
		return
	var picked: int = _ask(player, question.kind, question.prompt, question.options)
	if picked == NO_ANSWER:
		return
	var progress_events: Array[GameEvent] = []
	_masterpiece_rules.apply_progress(_working_state, question.options[picked], player, progress_events)
	_record_events(progress_events)


func descend(player: int) -> bool:
	# Plain-English implementation:
	# 1. Fail if stopped or the player isn't Ascended.
	# 2. Clear is_ascended and record ARTIST_DESCENDED; their completed mural
	#    may now Ascend them again at a later progress step (ruling R21).
	assert(false, "not implemented: step 2.2")
	return false


func end_turn() -> void:
	# Already ending (for example an end-of-turn passive): nothing to restart.
	if _has_stopped() or _working_state.phase == Phase.Kind.END:
		return
	# Whatever is still on the chain finishes resolving; then, instead of the
	# Turn Player being asked again, the phase rules run (and announce) the End
	# phase.
	_working_state.phase = Phase.Kind.END
	_working_state.phase_step = 0


# --- Inside the run ---

## True once nothing more may happen in this run: it stopped on a question, a
## replay mismatch was found, or the game is over.
func _has_stopped() -> bool:
	return _stopped_on_choice != null \
			or _found_replay_mismatch \
			or _working_state.outcome != GameState.Outcome.IN_PROGRESS


## Asks one question. Returns the recorded answer's option index, or NO_ANSWER
## when the run has stopped, stops here, or finds a replay mismatch.
func _ask(player: int, kind: PendingChoice.Kind, prompt: String, options: Array[ChoiceOption]) -> int:
	assert(not options.is_empty(), "A question needs at least one option: %s" % prompt)
	if _has_stopped():
		return NO_ANSWER
	var question: PendingChoice = PendingChoice.new()
	question.answering_player = player
	question.kind = kind
	question.prompt = prompt
	question.options = options

	var question_number: int = _asked_choice_fingerprints.size()
	var fingerprint: String = _fingerprint_of(question)
	var recorded_fingerprints: Array[String] = _record.asked_choice_fingerprints
	var was_asked_before: bool = question_number < recorded_fingerprints.size()
	var is_answered: bool = _next_answer_index < _answers.size()
	if (was_asked_before and recorded_fingerprints[question_number] != fingerprint) \
			or (is_answered and not was_asked_before):
		_found_replay_mismatch = true
		return NO_ANSWER
	_asked_choice_fingerprints.append(fingerprint)
	_working_state.choices_asked += 1
	question.choice_id = _working_state.choices_asked

	if not is_answered:
		_stopped_on_choice = question
		return NO_ANSWER
	var answer: int = _answers[_next_answer_index]
	_next_answer_index += 1
	if answer < 0 or answer >= options.size():
		_found_replay_mismatch = true
		return NO_ANSWER
	return answer


## SHA-256 of what gives an answer its meaning: who answers, the kind, and every
## option's value in order. Display text (prompt, descriptions) is left out, so
## rewording a card doesn't break saved games paused on its question.
func _fingerprint_of(question: PendingChoice) -> String:
	var option_values: Array[Dictionary] = []
	for option: ChoiceOption in question.options:
		option_values.append(KeyOrder.sorted_copy(option.value))
	var meaning: Dictionary = {
		"answering_player": question.answering_player,
		"kind": question.kind,
		"option_values": option_values,
	}
	var hashing: HashingContext = HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(var_to_bytes(meaning))
	return hashing.finish().hex_encode()


func _option(value: Dictionary, description: String) -> ChoiceOption:
	var option: ChoiceOption = ChoiceOption.new()
	option.value = value
	option.description = description
	return option


## Records an event, then resolves every passive trigger it fires before the
## caller's next action: the Turn Player's first, then the other player's, each
## Artist's passives in printed order (ruling R17).
func _record_event(
		kind: GameEvent.Kind,
		public_details: Dictionary,
		private_details: Dictionary = {},
		private_viewer: int = GameEvent.NO_PRIVATE_VIEWER) -> void:
	var event: GameEvent = GameEvent.new()
	event.kind = kind
	event.public_details = public_details
	event.private_details = private_details
	event.private_viewer = private_viewer
	var recorded: Array[GameEvent] = [event]
	_record_events(recorded)


## Records events another rule produced (damage, Masterpiece), in order, each
## followed by the triggers it fires.
func _record_events(produced: Array[GameEvent]) -> void:
	for event: GameEvent in produced:
		_events.append(event)
		_resolve_triggers_fired_by(event)


func _resolve_triggers_fired_by(event: GameEvent) -> void:
	var turn_player: int = _working_state.turn_player
	for player: int in [turn_player, 1 - turn_player]:
		var artist: ArtistDefinition = _catalog.artist(_working_state.players[player].artist_id)
		for passive: TriggerCondition in artist.passive_triggers:
			if _has_stopped():
				return
			# Copies, so a trigger condition can only look.
			if not passive.fires_on(_copy_of(event), _working_state.copy(), player):
				continue
			if _controlling_players.size() > MAXIMUM_TRIGGER_DEPTH:
				if not _found_runaway_trigger:
					push_error("Triggers nested more than %d deep; a passive of %s is probably firing itself. Deeper triggers are skipped." % [MAXIMUM_TRIGGER_DEPTH, artist.id])
				_found_runaway_trigger = true
				continue
			# An Artist's passive belongs to no unit's Ability card and to no chain
			# slot; card code finds its Artist through controlling_player().
			_controlling_players.append(player)
			_source_unit_ids.append(EffectReference.NO_UNIT)
			_chain_slot_indexes.append(NO_CHAIN_SLOT)
			passive.triggered_behaviour().resolve(self)
			_controlling_players.pop_back()
			_source_unit_ids.pop_back()
			_chain_slot_indexes.pop_back()


func _copy_of(event: GameEvent) -> GameEvent:
	var copy: GameEvent = GameEvent.new()
	copy.kind = event.kind
	copy.public_details = event.public_details.duplicate(true)
	copy.private_details = event.private_details.duplicate(true)
	copy.private_viewer = event.private_viewer
	return copy


## The chain slot of whatever is resolving right now. A nested trigger has none,
## even when the effect it interrupted does.
func _resolving_chain_slot() -> ChainSlot:
	var slot_index: int = _chain_slot_indexes.back()
	assert(slot_index != NO_CHAIN_SLOT, "Only a chain slot's own effect can use its target zone or direction.")
	var slot: ChainSlot = _working_state.chain.slot_at(slot_index)
	assert(slot != null, "There is no chain slot %d." % slot_index)
	return slot


## How many more of this summon the owner's Artist can put on the board: its pool
## size minus the ones already there.
func _summons_left(owner_player: int, definition_id: StringName) -> int:
	var artist: ArtistDefinition = _catalog.artist(_working_state.players[owner_player].artist_id)
	var on_board: int = 0
	for unit_id: int in _working_state.units:
		var candidate: Unit = _working_state.units[unit_id]
		if candidate.owner_player == owner_player and candidate.definition_id == definition_id:
			on_board += 1
	return artist.summon_pool.get(definition_id, 0) - on_board


## How many of `token` are still in their owner's pool: the pool size minus every
## one on a unit or in a zone. Callers place as many as remain (ruling R18). A token name belongs to one Artist, so the pool is
## that Artist's; a token no Artist in the match owns can't be placed.
func _tokens_left_in_pool(token: StringName) -> int:
	var owned: int = 0
	for player: PlayerState in _working_state.players:
		owned += _catalog.artist(player.artist_id).token_pool.get(token, 0)
	var in_use: int = 0
	for unit_id: int in _working_state.units:
		in_use += _working_state.units[unit_id].tokens.get(token, 0)
	for zone: Vector2i in _working_state.board.zone_tokens:
		in_use += _working_state.board.zone_tokens[zone].get(token, 0)
	return owned - in_use
