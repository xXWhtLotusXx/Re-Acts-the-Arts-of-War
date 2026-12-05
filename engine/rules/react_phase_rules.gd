class_name ReactPhaseRules
extends PhaseRules

## Setup and turn flow per the rulebook and rulings R4, R10, R14, Q3, Q4.
##
## Every event these rules produce is offered to both Artists' passives (the
## Turn Player's first, then in printed order); the ones that fire wait in the
## state's trigger queue and resolve one at a time before the match moves on.
## Start-of-turn and end-of-turn effects are passives that fire on TURN_STARTED
## and TURN_ENDING.

const OPENING_HAND_SIZE: int = 4
const DRAWS_PER_DRAW_PHASE: int = 1

var _catalog: CardCatalog
var _chain_rules: ChainRules
var _masterpiece_rules: MasterpieceRules
var _effect_runner: EffectRunner
var _deck_rules: DeckRules


func _init(
		catalog: CardCatalog,
		chain_rules: ChainRules,
		masterpiece_rules: MasterpieceRules,
		effect_runner: EffectRunner,
		deck_rules: DeckRules) -> void:
	_catalog = catalog
	_chain_rules = chain_rules
	_masterpiece_rules = masterpiece_rules
	_effect_runner = effect_runner
	_deck_rules = deck_rules


func run_setup(working_state: GameState, setup: MatchSetup, events: Array[GameEvent]) -> GameState:
	# The first player is decided before anything else (ruling R14); a coin
	# flip is the very first random draw (ruling Q4).
	match setup.settings.first_player_selection:
		RuleSettings.FirstPlayerSelection.COIN_FLIP:
			working_state.first_player = working_state.random_number_generator.next_integer_below(2)
		RuleSettings.FirstPlayerSelection.PLAYER_ONE:
			working_state.first_player = 0
		RuleSettings.FirstPlayerSelection.PLAYER_TWO:
			working_state.first_player = 1
	working_state.turn_player = working_state.first_player
	_emit(working_state, _event(GameEvent.Kind.FIRST_PLAYER_CHOSEN, {"player": working_state.first_player}), events)
	for player_state: PlayerState in working_state.players:
		var artist_unit: Unit = Unit.new()
		artist_unit.unit_id = working_state.next_unit_id
		artist_unit.owner_player = player_state.player_index
		artist_unit.definition_id = player_state.artist_id
		artist_unit.kind = Unit.Kind.ARTIST
		artist_unit.zone = working_state.board.start_zone_for(player_state.player_index)
		artist_unit.is_exhausted = false
		working_state.units[artist_unit.unit_id] = artist_unit
		working_state.next_unit_id += 1
	working_state.phase = Phase.Kind.SETUP
	working_state.phase_step = 0
	working_state.artists_set_up = 0
	return working_state


func advance_until_question(working_state: GameState, events: Array[GameEvent]) -> GameState:
	var state: GameState = working_state
	while state.outcome == GameState.Outcome.IN_PROGRESS and state.pending_choice == null:
		var next_state: GameState = _advance_one_step(state, events)
		# Null means the engine itself broke (an error has been reported);
		# stopping beats looping forever.
		if next_state == null:
			return state
		state = next_state
	return state


## One step of the match: the next queued passive, or the next part of the
## current phase. Returns the state to carry on with, or null if stuck.
func _advance_one_step(state: GameState, events: Array[GameEvent]) -> GameState:
	if not state.queued_triggers.is_empty():
		return _resolve_next_queued_trigger(state, events)
	match state.phase:
		Phase.Kind.SETUP:
			return _advance_setup(state, events)
		Phase.Kind.START_OF_TURN:
			return _advance_start_of_turn(state, events)
		Phase.Kind.MASTERPIECE:
			return _advance_masterpiece(state, events)
		Phase.Kind.DRAW:
			return _advance_draw(state, events)
		Phase.Kind.MAIN:
			if state.phase_step > 0:
				# The chain rules always leave a question, the End phase or a
				# finished game; nothing pending here means something broke.
				push_error("The Main phase has nothing to ask and nowhere to go.")
				return null
			state.phase_step = 1
			return _chain_rules.ask_play_or_pass(state, state.turn_player)
		Phase.Kind.END:
			return _advance_end(state, events)
	push_error("Phase %s has no rules to advance it." % Phase.Kind.keys()[state.phase])
	return null


func apply_masterpiece_progress(working_state: GameState, option: ChoiceOption, events: Array[GameEvent]) -> GameState:
	working_state.pending_choice = null
	var progress_events: Array[GameEvent] = []
	_masterpiece_rules.apply_progress(working_state, option, working_state.turn_player, progress_events)
	_emit_all(working_state, progress_events, events)
	return working_state


func resolution_finished(working_state: GameState, finished_record: ResolutionRecord, _events: Array[GameEvent]) -> GameState:
	if finished_record.kind == ResolutionRecord.Kind.RUNNING_SETUP:
		working_state.artists_set_up += 1
	return working_state


# --- Phases ---

## Each Artist's setup behaviour, first player first; then (rulebook setup
## step 7) the decks are shuffled and opening hands drawn.
func _advance_setup(state: GameState, events: Array[GameEvent]) -> GameState:
	if state.artists_set_up < state.players.size():
		var player: int = (state.first_player + state.artists_set_up) % state.players.size()
		if _catalog.artist(state.players[player].artist_id).setup_behaviour == null:
			state.artists_set_up += 1
			return state
		var record: ResolutionRecord = _record_for(state, ResolutionRecord.Kind.RUNNING_SETUP, player, BehaviourReference.Kind.ARTIST_SETUP, -1)
		var outcome: ResolutionOutcome = _run(record, events)
		if outcome == null:
			return null
		if outcome.is_finished:
			outcome.resulting_state.artists_set_up += 1
		return outcome.resulting_state
	for player_state: PlayerState in state.players:
		player_state.deck.assign(state.random_number_generator.shuffled(player_state.deck))
	for player: int in _players_turn_player_first(state):
		if state.players[player].has_deck:
			_draw(state, player, OPENING_HAND_SIZE, events)
	state.turn_number = 1
	state.turn_player = state.first_player
	_enter_phase(state, Phase.Kind.START_OF_TURN, events)
	return state


func _advance_start_of_turn(state: GameState, events: Array[GameEvent]) -> GameState:
	if state.phase_step == 0:
		state.phase_step = 1
		_emit(state, _event(GameEvent.Kind.TURN_STARTED, {"player": state.turn_player, "turn_number": state.turn_number}), events)
		return state
	_enter_phase(state, Phase.Kind.MASTERPIECE, events)
	return state


func _advance_masterpiece(state: GameState, events: Array[GameEvent]) -> GameState:
	# The first player's first turn skips the Masterpiece phase (rulebook).
	if state.phase_step == 0 and state.turn_number > 1:
		state.phase_step = 1
		var question: PendingChoice = _masterpiece_rules.progress_question(state, state.turn_player)
		if question != null:
			state.choices_asked = question.choice_id
			state.pending_choice = question
			return state
	_enter_phase(state, Phase.Kind.DRAW, events)
	return state


## Both players draw, the Turn Player first (rulebook), one per step so the
## passives a draw fires resolve before the next player draws (ruling R17).
func _advance_draw(state: GameState, events: Array[GameEvent]) -> GameState:
	var drawing_order: Array[int] = _players_turn_player_first(state)
	if state.phase_step < drawing_order.size():
		var player: int = drawing_order[state.phase_step]
		state.phase_step += 1
		_draw(state, player, DRAWS_PER_DRAW_PHASE, events)
		return state
	_enter_phase(state, Phase.Kind.MAIN, events)
	return state


## Refresh every unit, then end-of-turn effects, then pass the turn (ruling Q3).
func _advance_end(state: GameState, events: Array[GameEvent]) -> GameState:
	if state.phase_step == 0:
		state.phase_step = 1
		# The Main phase (or an effect ending the turn) only set the phase; the
		# End phase is announced here, once, as it starts.
		_emit(state, _event(GameEvent.Kind.PHASE_CHANGED, {"phase": Phase.Kind.END}), events)
		for unit_id: int in KeyOrder.sorted_keys(state.units):
			var refreshing: Unit = state.units[unit_id]
			if refreshing.is_exhausted:
				refreshing.is_exhausted = false
				_emit(state, _event(GameEvent.Kind.UNIT_REFRESHED, {"unit_id": unit_id}), events)
		_emit(state, _event(GameEvent.Kind.TURN_ENDING, {"player": state.turn_player, "turn_number": state.turn_number}), events)
		return state
	state.turn_player = 1 - state.turn_player
	state.turn_number += 1
	_enter_phase(state, Phase.Kind.START_OF_TURN, events)
	return state


# --- Queued passives ---

func _resolve_next_queued_trigger(state: GameState, events: Array[GameEvent]) -> GameState:
	var trigger: QueuedTrigger = state.queued_triggers.pop_front()
	if state.players[trigger.player].artist_id != trigger.artist_id:
		return state
	var record: ResolutionRecord = _record_for(state, ResolutionRecord.Kind.RESOLVING_TRIGGER, trigger.player, BehaviourReference.Kind.ARTIST_PASSIVE, trigger.passive_index)
	var outcome: ResolutionOutcome = _run(record, events)
	return null if outcome == null else outcome.resulting_state


## Records an event these rules produced and queues every passive it fires.
func _emit(state: GameState, event: GameEvent, events: Array[GameEvent]) -> void:
	events.append(event)
	for player: int in _players_turn_player_first(state):
		var artist: ArtistDefinition = _catalog.artist(state.players[player].artist_id)
		for passive_index: int in range(artist.passive_triggers.size()):
			# Copies, so a trigger condition can only look.
			if artist.passive_triggers[passive_index].fires_on(_copy_of(event), state.copy(), player):
				var trigger: QueuedTrigger = QueuedTrigger.new()
				trigger.player = player
				trigger.artist_id = artist.id
				trigger.passive_index = passive_index
				state.queued_triggers.append(trigger)


func _emit_all(state: GameState, produced: Array[GameEvent], events: Array[GameEvent]) -> void:
	for event: GameEvent in produced:
		_emit(state, event, events)


# --- Small helpers ---

func _draw(state: GameState, player: int, count: int, events: Array[GameEvent]) -> void:
	for draw_number: int in range(count):
		if state.outcome != GameState.Outcome.IN_PROGRESS:
			return
		var draw_events: Array[GameEvent] = []
		var did_draw: bool = _deck_rules.draw_card(state, player, draw_events)
		_emit_all(state, draw_events, events)
		if not did_draw:
			return


func _enter_phase(state: GameState, phase: Phase.Kind, events: Array[GameEvent]) -> void:
	state.phase = phase
	state.phase_step = 0
	_emit(state, _event(GameEvent.Kind.PHASE_CHANGED, {"phase": phase}), events)


## Runs a setup or passive resolution for the first time. Returns null after a
## replay mismatch, which a first run (no answers yet) can only hit if the engine
## itself is broken; the runner has already reported it.
func _run(record: ResolutionRecord, events: Array[GameEvent]) -> ResolutionOutcome:
	var outcome: ResolutionOutcome = _effect_runner.run(record)
	if outcome.is_replay_mismatch:
		return null
	events.append_array(outcome.new_events)
	return outcome


func _record_for(state: GameState, kind: ResolutionRecord.Kind, player: int, source_kind: BehaviourReference.Kind, passive_index: int) -> ResolutionRecord:
	var record: ResolutionRecord = ResolutionRecord.new()
	record.kind = kind
	record.source = BehaviourReference.new()
	record.source.kind = source_kind
	record.source.card_id = &""
	record.source.effect_index = -1
	record.source.unit_id = BehaviourReference.NO_UNIT
	record.source.artist_id = state.players[player].artist_id
	record.source.passive_index = passive_index
	record.chain_slot_index = -1
	record.controlling_player = player
	record.starting_state = state.to_dict()
	return record


func _players_turn_player_first(state: GameState) -> Array[int]:
	var order: Array[int] = [state.turn_player, 1 - state.turn_player]
	return order


func _copy_of(event: GameEvent) -> GameEvent:
	return GameEvent.from_dict(event.to_dict())


func _event(kind: GameEvent.Kind, public_details: Dictionary) -> GameEvent:
	var event: GameEvent = GameEvent.new()
	event.kind = kind
	event.public_details = public_details
	event.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	return event
