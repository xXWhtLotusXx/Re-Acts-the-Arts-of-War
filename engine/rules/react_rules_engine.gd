class_name ReactRulesEngine
extends RulesEngine

## The Re;ACT rules. Every collaborator is an interface passed in from the
## composition root.

var _catalog: CardCatalog
var _phase_rules: PhaseRules
var _chain_rules: ChainRules
var _effect_runner: EffectRunner


func _init(
		catalog: CardCatalog,
		phase_rules: PhaseRules,
		chain_rules: ChainRules,
		effect_runner: EffectRunner) -> void:
	_catalog = catalog
	_phase_rules = phase_rules
	_chain_rules = chain_rules
	_effect_runner = effect_runner


func start_match(setup: MatchSetup) -> StepResult:
	var state: GameState = GameState.new()
	state.turn_number = 0
	state.turn_player = 0
	state.first_player = 0
	state.phase = Phase.Kind.SETUP
	state.phase_step = 0
	state.next_unit_id = 1
	state.board = Board.new()
	state.chain = Chain.new()
	state.chain.capacity = Chain.STANDARD_CAPACITY
	state.masterpiece = MasterpieceZone.new()
	for slot: int in range(MasterpieceZone.SLOT_COUNT):
		state.masterpiece.slot_owner.append(MasterpieceZone.EMPTY)
		state.masterpiece.slot_card_position.append(MasterpieceZone.EMPTY)
	state.random_number_generator = SeededRandomNumberGenerator.from_seed(setup.random_seed)
	state.choices_asked = 0
	state.artists_set_up = 0
	state.outcome = GameState.Outcome.IN_PROGRESS
	var artist_ids: Array[StringName] = [setup.player_one_artist_id, setup.player_two_artist_id]
	for player_index: int in range(artist_ids.size()):
		state.players.append(_new_player(player_index, _catalog.artist(artist_ids[player_index])))

	var events: Array[GameEvent] = [_event(GameEvent.Kind.MATCH_STARTED, setup.to_dict())]
	state = _phase_rules.run_setup(state, setup, events)
	state = _phase_rules.advance_until_question(state, events)
	assert(not _is_stuck(state), "The match couldn't reach its first question.")
	return _result(state, events, StepResult.Rejection.NONE)


func apply_answer(state: GameState, answer: Command) -> StepResult:
	var rejection: StepResult.Rejection = _rejection_for(state, answer)
	if rejection != StepResult.Rejection.NONE:
		# A copy, so a caller changing the rejected result can't change its input.
		var no_events: Array[GameEvent] = []
		return _result(state.copy(), no_events, rejection)

	var working_state: GameState = state.copy()
	var events: Array[GameEvent] = []
	if working_state.open_resolution != null:
		var record: ResolutionRecord = ResolutionRecord.from_dict(working_state.open_resolution.to_dict())
		record.answers.append(answer.option_index)
		var outcome: ResolutionOutcome = _effect_runner.run(record)
		if outcome.is_replay_mismatch:
			var no_events: Array[GameEvent] = []
			return _result(state.copy(), no_events, StepResult.Rejection.REPLAY_MISMATCH)
		events.append_array(outcome.new_events)
		working_state = outcome.resulting_state
		if outcome.is_finished:
			working_state = _carry_on_after(working_state, record, events)
	else:
		var question: PendingChoice = working_state.pending_choice
		var option: ChoiceOption = question.options[answer.option_index]
		match question.kind:
			PendingChoice.Kind.PLAY_OR_PASS:
				working_state = _chain_rules.apply_play_or_pass(working_state, option, answer.player, events)
			PendingChoice.Kind.PROGRESS_MASTERPIECE:
				working_state = _phase_rules.apply_masterpiece_progress(working_state, option, events)
			_:
				assert(false, "A %s question with no open resolution has no rules to answer it." % PendingChoice.Kind.keys()[question.kind])
	working_state = _phase_rules.advance_until_question(working_state, events)
	if _is_stuck(working_state):
		var no_events: Array[GameEvent] = []
		return _result(state.copy(), no_events, StepResult.Rejection.ENGINE_FAULT)
	return _result(working_state, events, StepResult.Rejection.NONE)


## A match in progress with nothing to ask can never move again; the rules have
## already reported why.
func _is_stuck(working_state: GameState) -> bool:
	return working_state.outcome == GameState.Outcome.IN_PROGRESS and working_state.pending_choice == null


## Hands a finished resolution back to whichever rules opened it.
func _carry_on_after(working_state: GameState, record: ResolutionRecord, events: Array[GameEvent]) -> GameState:
	match record.kind:
		ResolutionRecord.Kind.PAYING_COST, ResolutionRecord.Kind.RESOLVING_CHAIN_SLOT:
			return _chain_rules.resolution_finished(working_state, record, events)
	return _phase_rules.resolution_finished(working_state, record, events)


func _rejection_for(state: GameState, answer: Command) -> StepResult.Rejection:
	if state.outcome != GameState.Outcome.IN_PROGRESS:
		return StepResult.Rejection.GAME_ALREADY_OVER
	if state.pending_choice == null:
		return StepResult.Rejection.ENGINE_FAULT
	if answer.player != state.pending_choice.answering_player:
		return StepResult.Rejection.WRONG_PLAYER
	if answer.choice_id != state.pending_choice.choice_id:
		return StepResult.Rejection.STALE_CHOICE
	if answer.option_index < 0 or answer.option_index >= state.pending_choice.options.size():
		return StepResult.Rejection.OPTION_OUT_OF_RANGE
	return StepResult.Rejection.NONE


## A player at the start of a match: their deck lists each card as many times as
## its copies say, in the Artist's listed order (it is shuffled during setup).
func _new_player(player_index: int, artist: ArtistDefinition) -> PlayerState:
	var player: PlayerState = PlayerState.new()
	player.player_index = player_index
	player.artist_id = artist.id
	player.has_deck = artist.has_deck
	if artist.has_deck:
		for card_id: StringName in artist.deck_card_ids:
			for copy_number: int in range(_catalog.card(card_id).copies):
				player.deck.append(card_id)
	player.damage = 0
	player.masterpiece_supply.assign([0, 1, 2])
	player.is_ascended = false
	return player


func _result(state: GameState, events: Array[GameEvent], rejection: StepResult.Rejection) -> StepResult:
	var result: StepResult = StepResult.new()
	result.state = state
	result.events = events
	result.rejection = rejection
	return result


func _event(kind: GameEvent.Kind, public_details: Dictionary) -> GameEvent:
	var event: GameEvent = GameEvent.new()
	event.kind = kind
	event.public_details = public_details
	event.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	return event
