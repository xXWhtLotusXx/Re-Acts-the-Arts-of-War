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
	# Plain-English implementation:
	# 1. Keep the card catalog, chain rules, Masterpiece rules, effect runner and deck
	#    rules for later use.
	_catalog = catalog
	_chain_rules = chain_rules
	_masterpiece_rules = masterpiece_rules
	_effect_runner = effect_runner
	_deck_rules = deck_rules


func run_setup(working_state: GameState, setup: MatchSetup, events: Array[GameEvent]) -> GameState:
	# Plain-English implementation (only the parts that never ask a question):
	# 1. Choose the first player before anything else (ruling R14):
	#    COIN_FLIP draws next_integer_below(2) as the very first random draw
	#    (ruling Q4); PLAYER_ONE / PLAYER_TWO use the override. Set first_player
	#    and turn_player, and record FIRST_PLAYER_CHOSEN (offering it to passives).
	# 2. Place each Artist's unit refreshed on its start zone.
	# 3. Set phase to SETUP and artists_set_up to 0. The Artists' setup
	#    behaviours may ask questions, so advance_until_question runs them, then
	#    shuffles the decks.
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
	# Plain-English implementation (loop until a question is pending or the
	# game is over; stop, without looping, if a step reports the engine broke):
	# 1. Each step first resolves the next queued passive trigger, if any;
	#    otherwise it advances the current phase.
	# 2. SETUP: for each Artist, first player first, run its setup behaviour as
	#    a resolution (an Artist with none is skipped); a question stops here,
	#    and artists_set_up goes up by 1 when one finishes. Once both are done,
	#    shuffle every deck, each player with a deck draws OPENING_HAND_SIZE
	#    cards (Turn Player first), turn_number becomes 1, go to START_OF_TURN.
	# 3. START_OF_TURN: record TURN_STARTED (start-of-turn passives queue on
	#    it), then go to MASTERPIECE.
	# 4. MASTERPIECE: skipped on turn 1; otherwise ask the Turn Player the
	#    progress question (ruling R10), if there is one; then go to DRAW.
	# 5. DRAW: each player draws 1, the Turn Player first, one per step so the
	#    passives a draw fires resolve before the next draw (ruling R17); the
	#    deck rules handle the hand limit and an empty deck. Then MAIN.
	# 6. MAIN: ask the Turn Player PLAY_OR_PASS once; the chain rules take it
	#    from there. Arriving again with nothing pending is an engine fault.
	# 7. END: announce the End phase, refresh every exhausted unit, record
	#    TURN_ENDING (end-of-turn passives queue on it, ruling Q3); then make the
	#    other player the Turn Player, add 1 to turn_number, go to START_OF_TURN.
	# game is over):
	# 0. SETUP: while artists_set_up < 2, open a resolution for the next
	#    Artist's setup behaviour (first player first) and run it. If it stops
	#    on a question, store the question and return; the answer resumes it,
	#    and when it finishes artists_set_up goes up by 1. Once both are done,
	#    each player with a deck draws OPENING_HAND_SIZE cards, turn_number
	#    becomes 1 and the phase becomes START_OF_TURN.
	# 1. START_OF_TURN: resolve start-of-turn passive triggers, the Turn Player's
	#    first; then go to MASTERPIECE.
	# 2. MASTERPIECE: skip on the first player's first turn; otherwise ask the
	#    Turn Player the progress question (ruling R10) and stop.
	# 3. DRAW: both players draw 1, the Turn Player first. A draw at the hand
	#    limit fails; an empty deck loses unless the Artist has no deck (R4).
	#    Then MAIN.
	# 4. MAIN: when the chain is empty, ask the Turn Player PLAY_OR_PASS (their
	#    Intentions, or Pass to end the Main phase); when the chain is building,
	#    ask whoever has priority; when it is resolving, run the next slot.
	# 5. END: refresh every exhausted unit of both players; resolve end-of-turn
	#    triggers, the Turn Player's first (ruling Q3); make the other player the
	#    Turn Player, add 1 to turn_number, go to START_OF_TURN.
	# 6. Stop as soon as outcome is not IN_PROGRESS (phase GAME_OVER, no question).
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
	# Plain-English implementation:
	# 1. If a passive trigger is queued, resolve the next one and return.
	# 2. Otherwise advance the current phase: SETUP, START_OF_TURN, MASTERPIECE,
	#    DRAW and END each have their own step.
	# 3. MAIN: on its first step, mark step 1 and ask the Turn Player to play or
	#    pass; reaching it again with nothing pending means the engine broke, so
	#    report an error and return null.
	# 4. A phase with no rules: report an error and return null.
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
	# Plain-English implementation:
	# 1. Clear the pending question.
	# 2. Let the Masterpiece rules apply the Turn Player's chosen progress, gathering
	#    its events.
	# 3. Emit those events so passives can fire on them, and return the state.
	working_state.pending_choice = null
	var progress_events: Array[GameEvent] = []
	_masterpiece_rules.apply_progress(working_state, option, working_state.turn_player, progress_events)
	_emit_all(working_state, progress_events, events)
	return working_state


func resolution_finished(working_state: GameState, finished_record: ResolutionRecord, _events: Array[GameEvent]) -> GameState:
	# Plain-English implementation:
	# 1. If an Artist's setup behaviour finished, add 1 to artists_set_up.
	# 2. Return the state.
	if finished_record.kind == ResolutionRecord.Kind.RUNNING_SETUP:
		working_state.artists_set_up += 1
	return working_state


# --- Phases ---

## Each Artist's setup behaviour, first player first; then (rulebook setup
## step 7) the decks are shuffled and opening hands drawn.
func _advance_setup(state: GameState, events: Array[GameEvent]) -> GameState:
	# Plain-English implementation:
	# 1. While an Artist is not yet set up, pick the next one, first player first.
	#    With no setup behaviour, count it as set up and return.
	# 2. Otherwise run its setup behaviour; return null after a replay mismatch.
	#    If it finished, count it as set up. Return its state either way.
	# 3. Once every Artist is set up, shuffle each deck with the game's random
	#    number generator.
	# 4. Each player with a deck draws OPENING_HAND_SIZE cards, the Turn Player
	#    first.
	# 5. Set turn 1 with the first player as Turn Player, enter START_OF_TURN and
	#    return the state.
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
	# Plain-English implementation:
	# 1. On the first step, move to step 1, emit TURN_STARTED (start-of-turn
	#    passives fire on it) and return.
	# 2. On the next step, enter the MASTERPIECE phase.
	if state.phase_step == 0:
		state.phase_step = 1
		_emit(state, _event(GameEvent.Kind.TURN_STARTED, {"player": state.turn_player, "turn_number": state.turn_number}), events)
		return state
	_enter_phase(state, Phase.Kind.MASTERPIECE, events)
	return state


func _advance_masterpiece(state: GameState, events: Array[GameEvent]) -> GameState:
	# Plain-English implementation:
	# 1. On the first step of any turn but the first, move to step 1 and ask the
	#    Masterpiece rules for the Turn Player's progress question.
	# 2. If there is a question, count it as asked, store it as pending and return.
	# 3. Otherwise (no question, the first turn, or already answered) enter DRAW.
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
	# Plain-English implementation:
	# 1. List the players, the Turn Player first.
	# 2. While a player has not drawn yet, move to the next step and draw
	#    DRAWS_PER_DRAW_PHASE cards for that player, then return.
	# 3. Once both have drawn, enter the MAIN phase.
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
	# Plain-English implementation:
	# 1. On the first step, move to step 1 and emit PHASE_CHANGED for END.
	# 2. Refresh every exhausted unit in unit id order, emitting UNIT_REFRESHED
	#    for each.
	# 3. Emit TURN_ENDING (end-of-turn passives fire on it) and return.
	# 4. On the next step, make the other player the Turn Player, add 1 to
	#    turn_number and enter START_OF_TURN.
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
	# Plain-English implementation:
	# 1. Take the oldest queued trigger.
	# 2. If the player's Artist has changed since it was queued, drop it and return
	#    the state.
	# 3. Otherwise run that Artist passive as a RESOLVING_TRIGGER resolution,
	#    carrying the event that fired it.
	# 4. Return its state, or null after a replay mismatch.
	var trigger: QueuedTrigger = state.queued_triggers.pop_front()
	if state.players[trigger.player].artist_id != trigger.artist_id:
		return state
	var record: ResolutionRecord = _record_for(state, ResolutionRecord.Kind.RESOLVING_TRIGGER, trigger.player, BehaviourReference.Kind.ARTIST_PASSIVE, trigger.passive_index)
	record.triggering_event = trigger.event
	var outcome: ResolutionOutcome = _run(record, events)
	return null if outcome == null else outcome.resulting_state


## Records an event these rules produced and queues every passive it fires.
func _emit(state: GameState, event: GameEvent, events: Array[GameEvent]) -> void:
	# Plain-English implementation:
	# 1. Record the event.
	# 2. For each player, the Turn Player first, offer a copy of the event and of the
	#    state to each of their Artist's passive triggers in printed order.
	# 3. Queue a trigger for every passive that fires, with its own copy of the
	#    event.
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
				trigger.event = _copy_of(event)
				state.queued_triggers.append(trigger)


func _emit_all(state: GameState, produced: Array[GameEvent], events: Array[GameEvent]) -> void:
	# Plain-English implementation:
	# 1. Emit each produced event in order.
	for event: GameEvent in produced:
		_emit(state, event, events)


# --- Small helpers ---

func _draw(state: GameState, player: int, count: int, events: Array[GameEvent]) -> void:
	# Plain-English implementation:
	# 1. Repeat up to count times, stopping once the game is over.
	# 2. Ask the deck rules to draw one card and emit the events it produced.
	# 3. Stop at the first draw that did not happen.
	for draw_number: int in range(count):
		if state.outcome != GameState.Outcome.IN_PROGRESS:
			return
		var draw_events: Array[GameEvent] = []
		var did_draw: bool = _deck_rules.draw_card(state, player, draw_events)
		_emit_all(state, draw_events, events)
		if not did_draw:
			return


func _enter_phase(state: GameState, phase: Phase.Kind, events: Array[GameEvent]) -> void:
	# Plain-English implementation:
	# 1. Set the phase and reset its step to 0.
	# 2. Emit PHASE_CHANGED.
	state.phase = phase
	state.phase_step = 0
	_emit(state, _event(GameEvent.Kind.PHASE_CHANGED, {"phase": phase}), events)


## Runs a setup or passive resolution for the first time. Returns null after a
## replay mismatch, which a first run (no answers yet) can only hit if the engine
## itself is broken; the runner has already reported it.
func _run(record: ResolutionRecord, events: Array[GameEvent]) -> ResolutionOutcome:
	# Plain-English implementation:
	# 1. Run the resolution with the effect runner.
	# 2. Return null after a replay mismatch.
	# 3. Otherwise keep its new events and return the outcome.
	var outcome: ResolutionOutcome = _effect_runner.run(record)
	if outcome.is_replay_mismatch:
		return null
	events.append_array(outcome.new_events)
	return outcome


func _record_for(state: GameState, kind: ResolutionRecord.Kind, player: int, source_kind: BehaviourReference.Kind, passive_index: int) -> ResolutionRecord:
	# Plain-English implementation:
	# 1. Make a resolution record of the given kind whose source is the player's
	#    Artist behaviour of the given kind (no card, effect or unit; the given
	#    passive index).
	# 2. Tie it to no chain slot and to the player, and snapshot the state as its
	#    starting state.
	# 3. Return it.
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
	# Plain-English implementation:
	# 1. Return the Turn Player, then the other player.
	var order: Array[int] = [state.turn_player, 1 - state.turn_player]
	return order


func _copy_of(event: GameEvent) -> GameEvent:
	# Plain-English implementation:
	# 1. Return a copy of the event made through its dictionary form.
	return GameEvent.from_dict(event.to_dict())


func _event(kind: GameEvent.Kind, public_details: Dictionary) -> GameEvent:
	# Plain-English implementation:
	# 1. Make a public event of the given kind with the given details and no
	#    private viewer, and return it.
	var event: GameEvent = GameEvent.new()
	event.kind = kind
	event.public_details = public_details
	event.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	return event
