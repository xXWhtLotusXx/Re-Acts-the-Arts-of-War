class_name ReactChainRules
extends ChainRules

## React Chain rules per the rulebook and ruling Q1.

var _catalog: CardCatalog
var _effect_runner: EffectRunner


func _init(catalog: CardCatalog, effect_runner: EffectRunner) -> void:
	# Plain-English implementation:
	# 1. Keep the card catalog and the effect runner for later use.
	_catalog = catalog
	_effect_runner = effect_runner


func play_or_pass_question(working_state: GameState, player: int) -> PendingChoice:
	# Plain-English implementation:
	# 1. Collect candidate effects in a fixed order: the player's hand in hand
	#    order, then their Ability cards in the Artist's listed order (the
	#    Ascended side of the Artist Ability card while Ascended; one entry per
	#    owned unit of the card's unit kind, in unit-id order), each card's effect
	#    boxes in printed order.
	# 2. Skip a card already offered and an Ability card already on the chain.
	#    Keep an effect when the chain is not resolving and:
	#    - Intention: player is the Turn Player and the chain is empty;
	#    - Reaction: the chain is not empty and not full;
	#    - and the effect runner says its cost can be paid in the state as if it
	#      had been played (off the hand, on its slot).
	# 3. Options: each kept effect as {"card_id", "effect_index", "unit_id",
	#    "play_or_pass": PLAY}, then Pass last. When the chain is empty, Pass
	#    means "End my Main phase".
	# 4. Return a PLAY_OR_PASS PendingChoice with choice_id choices_asked + 1.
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
	# Plain-English implementation:
	# 1. Build the play-or-pass question for the player.
	# 2. Count it as asked (choices_asked takes its choice_id) and store it as the
	#    pending question.
	# 3. Return the same working state.
	var question: PendingChoice = play_or_pass_question(working_state, player)
	working_state.choices_asked = question.choice_id
	working_state.pending_choice = question
	return working_state


func apply_play_or_pass(working_state: GameState, option: ChoiceOption, player: int, events: Array[GameEvent]) -> GameState:
	# Plain-English implementation:
	# 1. Pass with an empty chain: the Turn Player ends their Main phase -> END.
	# 2. Pass with a building chain: add 1 to consecutive_passes, record
	#    PRIORITY_PASSED. At 2 passes in a row, start resolving (is_resolving).
	#    Otherwise priority goes to the other player.
	# 3. Playing an effect:
	#    a. Move an Action card from hand to the chain (Ability cards stay put).
	#    b. Add a ChainSlot at next_slot_number(), owned by `player`.
	#    c. Reset consecutive_passes to 0, so a player who passed may react again
	#       (ruling Q1). Record CARD_PLAYED_TO_CHAIN.
	#    d. Open a PAYING_COST resolution for the slot and run it (costs are paid
	#       immediately, rulebook; targets and directions go on the slot).
	#    e. If the chain is now full (5), start resolving at once.
	#    f. Otherwise priority goes to the other player.
	# 4. Resolving runs slots from the highest number down to 1; each slot's
	#    Action card goes to its owner's discard pile after it resolves, and the
	#    chain is cleared after slot 1 (CHAIN_CLEARED). The Turn Player may then
	#    start a new chain.
	working_state.pending_choice = null
	if option.value["play_or_pass"] == PlayOrPass.PASS:
		return _pass(working_state, player, events)
	return _play(working_state, EffectReference.from_dict(option.value), player, events)


func resolution_finished(working_state: GameState, finished_record: ResolutionRecord, events: Array[GameEvent]) -> GameState:
	# Plain-English implementation:
	# 1. A finished cost payment: carry on as after any paid cost (resolve a full
	#    chain, or give priority to the other player).
	# 2. A finished chain slot: stop if the game has ended; otherwise take the slot
	#    off the chain and keep resolving down the chain.
	# 3. Any other kind of resolution is an engine error: assert and return the state
	#    unchanged.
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
	# Plain-English implementation:
	# 1. With an empty chain, only the Turn Player can pass: set the phase to END
	#    (step 0) and return; the phase rules announce and run the End phase.
	# 2. Otherwise add 1 to consecutive_passes and record PRIORITY_PASSED.
	# 3. At the passes needed to resolve, start resolving the chain.
	# 4. Otherwise ask the other player to play or pass.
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
	# Plain-English implementation:
	# 1. Put the effect on the next chain slot.
	# 2. Reset consecutive_passes to 0 so a player who passed may react again
	#    (ruling Q1), and record CARD_PLAYED_TO_CHAIN.
	# 3. Run the slot's PAYING_COST resolution at once (rulebook).
	# 4. On a replay mismatch (only possible if the engine is broken), return the
	#    state untouched.
	# 5. Keep the run's new events. If the cost stopped on a question, return its
	#    state; the answer carries on through resolution_finished.
	# 6. Otherwise carry on as after any paid cost.
	var chain: Chain = working_state.chain
	var slot: ChainSlot = _put_on_chain(working_state, reference, player)
	# Any card played re-opens priority, so a player who passed may react again
	# (ruling Q1).
	chain.consecutive_passes = 0
	events.append(_slot_event(GameEvent.Kind.CARD_PLAYED_TO_CHAIN, slot, {
		"player": player,
		"slot_index": slot.index,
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
	# Plain-English implementation:
	# 1. If the card is an Action card, take it out of the player's hand.
	# 2. Make a face-up slot numbered next_slot_number(), owned by the player, with
	#    the effect as its source.
	# 3. Add the slot to the chain and return it.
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
	# Plain-English implementation:
	# 1. If the game has ended, return the state as it is.
	# 2. If the chain is now full, start resolving it.
	# 3. Otherwise ask the other player to play or pass.
	if working_state.outcome != GameState.Outcome.IN_PROGRESS:
		return working_state
	if working_state.chain.is_full():
		return _start_resolving(working_state, events)
	return ask_play_or_pass(working_state, _opponent_of(player))


# --- Resolution ---

func _start_resolving(working_state: GameState, events: Array[GameEvent]) -> GameState:
	# Plain-English implementation:
	# 1. Mark the chain as resolving.
	# 2. Record CHAIN_RESOLUTION_STARTED with the number of slots.
	# 3. Resolve down the chain.
	working_state.chain.is_resolving = true
	events.append(_event(GameEvent.Kind.CHAIN_RESOLUTION_STARTED, {"slot_count": working_state.chain.slots.size()}))
	return _resolve_down_the_chain(working_state, events)


## Resolves slots from the highest number down (last in, first out) until one
## stops on a question, the game ends, or the chain is empty. An empty chain is
## cleared and the Turn Player may start another (rulebook).
func _resolve_down_the_chain(working_state: GameState, events: Array[GameEvent]) -> GameState:
	# Plain-English implementation:
	# 1. While the game is in progress, take the top (highest-numbered) slot.
	# 2. No slot left: stop resolving, reset consecutive_passes, record
	#    CHAIN_CLEARED. If an effect ended the turn (phase no longer MAIN), return;
	#    otherwise ask the Turn Player to play or pass.
	# 3. Record CHAIN_SLOT_RESOLVING for the slot (its number, owner, card,
	#    effect, unit and target), so the table can show the card's effect
	#    before the moves and hits it causes. Run the slot's
	#    RESOLVING_CHAIN_SLOT resolution. On a replay mismatch, take that event
	#    back and return the state from before it.
	# 4. Keep its new events. If it stopped on a question or ended the game, return
	#    its state without finishing the slot.
	# 5. Otherwise finish the slot and loop to the next one down.
	# 6. Return the state once the game is over.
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
		events.append(_slot_event(GameEvent.Kind.CHAIN_SLOT_RESOLVING, top, {
			"slot_index": top.index,
			"player": top.owner_player,
			"has_target_zone": top.has_target_zone,
			"target_zone": top.target_zone,
		}))
		var outcome: ResolutionOutcome = _effect_runner.run(_record_for(state, ResolutionRecord.Kind.RESOLVING_CHAIN_SLOT, top))
		if outcome.is_replay_mismatch:
			# Only possible on a first run if the engine itself is broken; the
			# runner has reported it. Stop rather than resolve past it.
			events.pop_back()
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
	# Plain-English implementation:
	# 1. Find the slot by its number and remove it from the chain.
	# 2. If its card is an Action card, put it on its owner's discard pile.
	# 3. Record CHAIN_SLOT_RESOLVED and return the state.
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
	# Plain-English implementation:
	# 1. Go through the candidate effects in their fixed order.
	# 2. Skip an effect already offered (same card, effect and unit) and an Ability
	#    card already on the chain.
	# 3. Keep an effect that may be played now and whose cost can be paid, noting it
	#    as offered.
	# 4. Return the kept effects.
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
	# Plain-English implementation:
	# 1. Only Ability cards count; anything else is never "on the chain" here.
	# 2. Treat both sides of the Artist Ability card as the same card.
	# 3. Return true when a slot holds the same card for the same unit; otherwise
	#    false.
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
	# Plain-English implementation:
	# 1. For each player's Artist, return it if the card is either side of its
	#    Artist Ability card.
	# 2. Otherwise return null.
	for player_state: PlayerState in working_state.players:
		var artist: ArtistDefinition = _catalog.artist(player_state.artist_id)
		if card_id == artist.artist_ability_card_id or card_id == artist.ascended_ability_card_id:
			return artist
	return null


func _candidate_effects(working_state: GameState, player: int) -> Array[EffectReference]:
	# Plain-English implementation:
	# 1. Add every effect of each card in the player's hand, in hand order, with no
	#    unit.
	# 2. For each Ability card in front of the player: if it names no unit kind, add
	#    its effects with no unit; otherwise add its effects once for each of the
	#    player's units of that kind, in unit id order.
	# 3. Return the candidates.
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
	# Plain-English implementation:
	# 1. Look up the player's Artist; assert that an Artist Ability card has an
	#    Ascended side.
	# 2. List the Artist's Ability cards in order, swapping the Artist Ability card
	#    for its Ascended side while the player is Ascended.
	# 3. Return the list.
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
	# Plain-English implementation:
	# 1. Make one effect reference per effect box of the card, in printed order,
	#    each tied to the given unit.
	# 2. Return them.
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
	# Plain-English implementation:
	# 1. Nothing may be played while the chain is resolving.
	# 2. An Intention: only the Turn Player, and only on an empty chain.
	# 3. A Reaction: only on a chain that is neither empty nor full.
	# 4. Anything else (a passive): never.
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
	# Plain-English implementation:
	# 1. Copy the state and put the effect on the copy's chain, as if played.
	# 2. Ask the effect runner whether the cost can be paid in that copy, using a
	#    PAYING_COST record for the slot.
	var as_if_played: GameState = working_state.copy()
	var slot: ChainSlot = _put_on_chain(as_if_played, reference, player)
	return _effect_runner.can_pay_cost(_record_for(as_if_played, ResolutionRecord.Kind.PAYING_COST, slot))


# --- Small helpers ---

func _record_for(working_state: GameState, kind: ResolutionRecord.Kind, slot: ChainSlot) -> ResolutionRecord:
	# Plain-English implementation:
	# 1. Make a resolution record of the given kind whose source is the slot's card
	#    effect (card, effect index and unit; no passive).
	# 2. Tie it to the slot's number and owner, and snapshot the state as its
	#    starting state.
	# 3. Return it.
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
	# Plain-English implementation:
	# 1. Look up the card and the effect box's label.
	# 2. Add the label in brackets when it has one.
	# 3. When the effect is played with a unit, add that unit's zone.
	# 4. Return "Play <card name><label><unit zone>".
	var card: CardDefinition = _catalog.card(reference.card_id)
	var label: String = card.effects[reference.effect_index].label
	var label_note: String = "" if label.is_empty() else " (%s)" % label
	var unit_note: String = ""
	if reference.unit_id != EffectReference.NO_UNIT:
		var zone: Vector2i = working_state.units[reference.unit_id].zone
		unit_note = " with the unit in (%d, %d)" % [zone.x, zone.y]
	return "Play %s%s%s" % [card.name, label_note, unit_note]


## An event about a chain slot's card: its card id, effect index and unit are
## public, unless the card lies face down (the Fortune Teller, ruling R6); then
## only its owner sees them and everyone else sees them blanked, as view_for
## blanks the slot itself.
func _slot_event(kind: GameEvent.Kind, slot: ChainSlot, details: Dictionary) -> GameEvent:
	# Plain-English implementation:
	# 1. Make a public event with the details.
	# 2. Face up: add the card id, effect index and unit id to its public part.
	# 3. Face down: add them blanked (&"", -1, NO_UNIT) to the public part and
	#    as they are to a private part for the slot's owner.
	var event: GameEvent = _event(kind, details)
	var identity: Dictionary = {
		"card_id": slot.source.card_id,
		"effect_index": slot.source.effect_index,
		"unit_id": slot.source.unit_id,
	}
	if not slot.is_face_down:
		event.public_details.merge(identity)
		return event
	event.public_details.merge({"card_id": &"", "effect_index": -1, "unit_id": EffectReference.NO_UNIT})
	event.private_details = identity
	event.private_viewer = slot.owner_player
	return event


func _event(kind: GameEvent.Kind, public_details: Dictionary) -> GameEvent:
	# Plain-English implementation:
	# 1. Make a public event of the given kind with the given details and no
	#    private viewer, and return it.
	var event: GameEvent = GameEvent.new()
	event.kind = kind
	event.public_details = public_details
	event.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	return event


func _opponent_of(player: int) -> int:
	# Plain-English implementation:
	# 1. Return the other player's index (0 and 1 swap).
	return 1 - player
