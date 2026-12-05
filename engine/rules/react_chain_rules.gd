class_name ReactChainRules
extends ChainRules

## React Chain rules per the rulebook and ruling Q1.

var _catalog: CardCatalog
var _effect_runner: EffectRunner


func _init(catalog: CardCatalog, effect_runner: EffectRunner) -> void:
	_catalog = catalog
	_effect_runner = effect_runner


func play_or_pass_question(working_state: GameState, player: int) -> PendingChoice:
	var chain: Chain = working_state.chain
	var question: PendingChoice = PendingChoice.new()
	question.choice_id = working_state.choices_asked + 1
	question.answering_player = player
	question.kind = PendingChoice.Kind.PLAY_OR_PASS
	question.prompt = "Start a chain or end your Main phase" if chain.is_empty() else "React or pass"
	for reference: EffectReference in _playable_effects(working_state, player):
		var option: ChoiceOption = ChoiceOption.new()
		option.value = reference.to_dict()
		option.value["play_or_pass"] = PlayOrPass.PLAY
		option.description = _describe_effect(working_state, reference)
		question.options.append(option)
	var pass_option: ChoiceOption = ChoiceOption.new()
	pass_option.value = {"play_or_pass": PlayOrPass.PASS}
	pass_option.description = "End my Main phase" if chain.is_empty() else "Pass"
	question.options.append(pass_option)
	return question


func ask_play_or_pass(working_state: GameState, player: int) -> GameState:
	var question: PendingChoice = play_or_pass_question(working_state, player)
	working_state.choices_asked = question.choice_id
	working_state.pending_choice = question
	return working_state


func apply_play_or_pass(working_state: GameState, option: ChoiceOption, player: int, events: Array[GameEvent]) -> GameState:
	working_state.pending_choice = null
	if option.value["play_or_pass"] == PlayOrPass.PASS:
		return _pass(working_state, player, events)
	return _play(working_state, EffectReference.from_dict(option.value), player, events)


func resolution_finished(working_state: GameState, finished_record: ResolutionRecord, events: Array[GameEvent]) -> GameState:
	match finished_record.kind:
		ResolutionRecord.Kind.PAYING_COST:
			return _after_cost_paid(working_state, finished_record.controlling_player, events)
		ResolutionRecord.Kind.RESOLVING_CHAIN_SLOT:
			if working_state.outcome != GameState.Outcome.IN_PROGRESS:
				return working_state
			return _resolve_down_the_chain(_finish_slot(working_state, finished_record.chain_slot_index, events), events)
	assert(false, "The chain rules don't carry on after a %s resolution." % ResolutionRecord.Kind.keys()[finished_record.kind])
	return working_state


# --- Priority ---

func _pass(working_state: GameState, player: int, events: Array[GameEvent]) -> GameState:
	var chain: Chain = working_state.chain
	if chain.is_empty():
		# Only the Turn Player is ever asked with no chain: declining to start
		# another ends the Main phase, and the phase rules run the End phase.
		assert(player == working_state.turn_player, "Only the Turn Player can end the Main phase.")
		# The phase rules announce the End phase when they start it.
		working_state.phase = Phase.Kind.END
		working_state.phase_step = 0
		return working_state
	chain.consecutive_passes += 1
	events.append(_event(GameEvent.Kind.PRIORITY_PASSED, {"player": player}))
	if chain.consecutive_passes >= Chain.PASSES_TO_RESOLVE:
		return _start_resolving(working_state, events)
	return ask_play_or_pass(working_state, _opponent_of(player))


func _play(working_state: GameState, reference: EffectReference, player: int, events: Array[GameEvent]) -> GameState:
	var chain: Chain = working_state.chain
	var slot: ChainSlot = _put_on_chain(working_state, reference, player)
	# Any card played re-opens priority, so a player who passed may react again
	# (ruling Q1).
	chain.consecutive_passes = 0
	events.append(_event(GameEvent.Kind.CARD_PLAYED_TO_CHAIN, {
		"player": player,
		"slot_index": slot.index,
		"card_id": reference.card_id,
		"effect_index": reference.effect_index,
		"unit_id": reference.unit_id,
	}))
	# The cost is paid as soon as the card is played (rulebook); it may ask
	# questions, in which case the answer carries on through resolution_finished.
	var outcome: ResolutionOutcome = _effect_runner.run(_record_for(working_state, ResolutionRecord.Kind.PAYING_COST, slot))
	if outcome.is_replay_mismatch:
		# A first run has no recorded answers to mismatch; the runner has
		# already reported the error. Nothing it did is kept.
		return working_state
	events.append_array(outcome.new_events)
	if not outcome.is_finished:
		return outcome.resulting_state
	return _after_cost_paid(outcome.resulting_state, player, events)


## Moves an Action card out of the hand and onto the next slot (an Ability card
## stays in front of its owner), and returns that slot.
func _put_on_chain(working_state: GameState, reference: EffectReference, player: int) -> ChainSlot:
	if _catalog.card(reference.card_id).kind == CardDefinition.Kind.ACTION:
		working_state.players[player].hand.erase(reference.card_id)
	var slot: ChainSlot = ChainSlot.new()
	slot.index = working_state.chain.next_slot_number()
	slot.owner_player = player
	slot.source = reference
	slot.is_face_down = false
	working_state.chain.slots.append(slot)
	return slot


func _after_cost_paid(working_state: GameState, player: int, events: Array[GameEvent]) -> GameState:
	if working_state.outcome != GameState.Outcome.IN_PROGRESS:
		return working_state
	if working_state.chain.is_full():
		return _start_resolving(working_state, events)
	return ask_play_or_pass(working_state, _opponent_of(player))


# --- Resolution ---

func _start_resolving(working_state: GameState, events: Array[GameEvent]) -> GameState:
	working_state.chain.is_resolving = true
	events.append(_event(GameEvent.Kind.CHAIN_RESOLUTION_STARTED, {"slot_count": working_state.chain.slots.size()}))
	return _resolve_down_the_chain(working_state, events)


## Resolves slots from the highest number down (last in, first out) until one
## stops on a question, the game ends, or the chain is empty. An empty chain is
## cleared and the Turn Player may start another (rulebook).
func _resolve_down_the_chain(working_state: GameState, events: Array[GameEvent]) -> GameState:
	var state: GameState = working_state
	while state.outcome == GameState.Outcome.IN_PROGRESS:
		var top: ChainSlot = state.chain.top_slot()
		if top == null:
			state.chain.is_resolving = false
			state.chain.consecutive_passes = 0
			events.append(_event(GameEvent.Kind.CHAIN_CLEARED, {}))
			# An effect may have ended the turn (end_turn), in which case the
			# phase has moved on and the phase rules carry on instead.
			if state.phase != Phase.Kind.MAIN:
				return state
			return ask_play_or_pass(state, state.turn_player)
		var outcome: ResolutionOutcome = _effect_runner.run(_record_for(state, ResolutionRecord.Kind.RESOLVING_CHAIN_SLOT, top))
		if outcome.is_replay_mismatch:
			# Only possible on a first run if the engine itself is broken; the
			# runner has reported it. Stop rather than resolve past it.
			return state
		events.append_array(outcome.new_events)
		# A game that ended during the effect stops at once; the slot is not
		# finished either.
		if not outcome.is_finished or outcome.resulting_state.outcome != GameState.Outcome.IN_PROGRESS:
			return outcome.resulting_state
		state = _finish_slot(outcome.resulting_state, top.index, events)
	return state


## Takes a resolved slot off the chain. Its Action card goes to its owner's
## discard pile; an Ability card was never in the hand and stays available.
func _finish_slot(working_state: GameState, slot_index: int, events: Array[GameEvent]) -> GameState:
	var slot: ChainSlot = working_state.chain.slot_at(slot_index)
	working_state.chain.slots.erase(slot)
	if _catalog.card(slot.source.card_id).kind == CardDefinition.Kind.ACTION:
		working_state.players[slot.owner_player].discard_pile.append(slot.source.card_id)
	events.append(_event(GameEvent.Kind.CHAIN_SLOT_RESOLVED, {
		"slot_index": slot.index,
		"player": slot.owner_player,
		"card_id": slot.source.card_id,
		"effect_index": slot.source.effect_index,
	}))
	return working_state


# --- Which effects may be played ---

## The effects `player` may play right now, in a fixed order: hand cards in hand
## order, then Ability cards in the Artist's listed order (one entry per unit of
## the card's own unit kind, in unit-id order); each card's effect boxes in
## printed order. A card held twice is offered once.
func _playable_effects(working_state: GameState, player: int) -> Array[EffectReference]:
	var playable: Array[EffectReference] = []
	var offered: Dictionary[String, bool] = {}
	for candidate: EffectReference in _candidate_effects(working_state, player):
		var key: String = var_to_str(candidate.to_dict())
		if offered.has(key) or _is_on_the_chain(working_state, candidate):
			continue
		if _may_play_now(working_state, candidate, player) and _cost_can_be_paid(working_state, candidate, player):
			offered[key] = true
			playable.append(candidate)
	return playable


## An Ability card on the chain is in use until it resolves and returns to its
## owner (rulebook), so it can't be played again in the same chain.
func _is_on_the_chain(working_state: GameState, candidate: EffectReference) -> bool:
	if _catalog.card(candidate.card_id).kind != CardDefinition.Kind.ABILITY:
		return false
	var same_card_ids: Array[StringName] = [candidate.card_id]
	# Both sides of the Artist Ability card are one physical card.
	var artist: ArtistDefinition = _artist_owning(working_state, candidate.card_id)
	if artist != null and candidate.card_id in [artist.artist_ability_card_id, artist.ascended_ability_card_id]:
		same_card_ids.assign([artist.artist_ability_card_id, artist.ascended_ability_card_id])
	for slot: ChainSlot in working_state.chain.slots:
		if same_card_ids.has(slot.source.card_id) and slot.source.unit_id == candidate.unit_id:
			return true
	return false


func _artist_owning(working_state: GameState, card_id: StringName) -> ArtistDefinition:
	for player_state: PlayerState in working_state.players:
		var artist: ArtistDefinition = _catalog.artist(player_state.artist_id)
		if card_id == artist.artist_ability_card_id or card_id == artist.ascended_ability_card_id:
			return artist
	return null


func _candidate_effects(working_state: GameState, player: int) -> Array[EffectReference]:
	var candidates: Array[EffectReference] = []
	for card_id: StringName in working_state.players[player].hand:
		candidates.append_array(_effects_of(card_id, EffectReference.NO_UNIT))
	for card_id: StringName in _ability_card_ids(working_state, player):
		var unit_definition_id: StringName = _catalog.card(card_id).unit_definition_id
		if unit_definition_id == &"":
			candidates.append_array(_effects_of(card_id, EffectReference.NO_UNIT))
			continue
		for unit_id: int in KeyOrder.sorted_keys(working_state.units):
			var owned_unit: Unit = working_state.units[unit_id]
			if owned_unit.owner_player == player and owned_unit.definition_id == unit_definition_id:
				candidates.append_array(_effects_of(card_id, unit_id))
	return candidates


## The Ability cards in front of the player. While the Artist is Ascended, the
## Artist Ability card shows its Ascended side instead of its Normal side.
func _ability_card_ids(working_state: GameState, player: int) -> Array[StringName]:
	var player_state: PlayerState = working_state.players[player]
	var artist: ArtistDefinition = _catalog.artist(player_state.artist_id)
	assert(artist.artist_ability_card_id == &"" or artist.ascended_ability_card_id != &"",
			"%s's Artist Ability card has no Ascended side." % artist.id)
	var card_ids: Array[StringName] = []
	for card_id: StringName in artist.ability_card_ids:
		var is_flipped: bool = player_state.is_ascended and card_id == artist.artist_ability_card_id
		card_ids.append(artist.ascended_ability_card_id if is_flipped else card_id)
	return card_ids


func _effects_of(card_id: StringName, unit_id: int) -> Array[EffectReference]:
	var references: Array[EffectReference] = []
	for effect_index: int in range(_catalog.card(card_id).effects.size()):
		var reference: EffectReference = EffectReference.new()
		reference.card_id = card_id
		reference.effect_index = effect_index
		reference.unit_id = unit_id
		references.append(reference)
	return references


## Intentions start an empty chain, and only the Turn Player's; Reactions join a
## building chain that isn't full. Passives are never played.
func _may_play_now(working_state: GameState, reference: EffectReference, player: int) -> bool:
	var chain: Chain = working_state.chain
	if chain.is_resolving:
		return false
	match _catalog.card(reference.card_id).effects[reference.effect_index].type:
		EffectDefinition.Type.INTENTION:
			return player == working_state.turn_player and chain.is_empty()
		EffectDefinition.Type.REACTION:
			return not chain.is_empty() and not chain.is_full()
	return false


## Checked in the state pay_cost would see: the card off the hand and on its slot.
func _cost_can_be_paid(working_state: GameState, reference: EffectReference, player: int) -> bool:
	var as_if_played: GameState = working_state.copy()
	var slot: ChainSlot = _put_on_chain(as_if_played, reference, player)
	return _effect_runner.can_pay_cost(_record_for(as_if_played, ResolutionRecord.Kind.PAYING_COST, slot))


# --- Small helpers ---

func _record_for(working_state: GameState, kind: ResolutionRecord.Kind, slot: ChainSlot) -> ResolutionRecord:
	var record: ResolutionRecord = ResolutionRecord.new()
	record.kind = kind
	record.source = BehaviourReference.new()
	record.source.kind = BehaviourReference.Kind.CARD_EFFECT
	record.source.card_id = slot.source.card_id
	record.source.effect_index = slot.source.effect_index
	record.source.unit_id = slot.source.unit_id
	record.source.passive_index = -1
	record.chain_slot_index = slot.index
	record.controlling_player = slot.owner_player
	record.starting_state = working_state.to_dict()
	return record


func _describe_effect(working_state: GameState, reference: EffectReference) -> String:
	var card: CardDefinition = _catalog.card(reference.card_id)
	var label: String = card.effects[reference.effect_index].label
	var label_note: String = "" if label.is_empty() else " (%s)" % label
	var unit_note: String = ""
	if reference.unit_id != EffectReference.NO_UNIT:
		var zone: Vector2i = working_state.units[reference.unit_id].zone
		unit_note = " with the unit in (%d, %d)" % [zone.x, zone.y]
	return "Play %s%s%s" % [card.name, label_note, unit_note]


func _event(kind: GameEvent.Kind, public_details: Dictionary) -> GameEvent:
	var event: GameEvent = GameEvent.new()
	event.kind = kind
	event.public_details = public_details
	event.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	return event


func _opponent_of(player: int) -> int:
	return 1 - player
