class_name ReplayingEffectRunner
extends EffectRunner

## Runs a resolution by re-running it from its starting state with every answer
## recorded so far (the step 1.4 decision). Paused functions are never saved, so
## the whole in-progress state is plain data that can be saved and restored.

var _catalog: CardCatalog
var _context_factory: EffectContextFactory


func _init(catalog: CardCatalog, context_factory: EffectContextFactory) -> void:
	# Plain-English implementation:
	# 1. Keep the catalog and the context factory.
	_catalog = catalog
	_context_factory = context_factory


func run(record: ResolutionRecord) -> ResolutionOutcome:
	# Plain-English implementation:
	# 1. Rebuild a fresh working state from record.starting_state
	#    (GameState.from_dict), so earlier runs leave no trace.
	# 2. Ask the context factory for a context over that working state and a copy
	#    of record.answers.
	# 3. Look up the behaviour by record.source.kind:
	#    CARD_EFFECT    -> the effect box at effect_index on card card_id;
	#    ARTIST_SETUP   -> the setup behaviour of artist artist_id;
	#    ARTIST_PASSIVE -> the triggered behaviour of passive passive_index of
	#                      artist artist_id.
	# 4. A PAYING_COST record calls pay_cost(context); every other kind calls
	#    resolve(context). Triggers nested inside run in the same context.
	# 5. If the context found a replay mismatch, or the events already reported
	#    (record.reported_event_count of them) don't come out again with the same
	#    fingerprint, report an error and return an outcome marked
	#    is_replay_mismatch, with nothing applied.
	# 6. new_events are this run's events from record.reported_event_count
	#    onward; total_event_count is how many events this run produced in all.
	# 7. If the context stopped on a question, the outcome is not finished and
	#    carries that question; otherwise it is finished.
	# 8. Set the working state's pending question to that question. When
	#    finished, clear open_resolution; otherwise store a copy of the record as
	#    open_resolution with the new reported_event_count, the events'
	#    fingerprint and the asked-question fingerprints.
	# 9. The outcome's state is that working state, as it stands after the last
	#    action (before the question, when stopped).
	# A fresh working state every run, so earlier runs leave no trace.
	var working_state: GameState = GameState.from_dict(record.starting_state)
	var answers: Array[int] = record.answers.duplicate()
	var context: EffectRunContext = _context_factory.create_context(record, working_state, answers)

	var behaviour: CardEffect = _behaviour_for(record.source)
	if record.kind == ResolutionRecord.Kind.PAYING_COST:
		behaviour.pay_cost(context)
	else:
		behaviour.resolve(context)

	var outcome: ResolutionOutcome = ResolutionOutcome.new()
	var events: Array[GameEvent] = context.produced_events()
	# The events already reported must come out again, exactly; otherwise the
	# table has shown something this run didn't do.
	var repeats_reported_events: bool = (record.reported_event_count == 0
			or (events.size() >= record.reported_event_count
				and _fingerprint_of_events(events.slice(0, record.reported_event_count)) == record.reported_events_fingerprint))
	if context.found_replay_mismatch() or not repeats_reported_events:
		push_error("Replay mismatch: %s did not repeat the run its recorded answers were given in. Nothing was applied." % _describe(record))
		outcome.is_replay_mismatch = true
		return outcome

	outcome.total_event_count = events.size()
	outcome.new_events.assign(events.slice(record.reported_event_count))
	outcome.raised_choice = context.stopped_on_choice()
	outcome.is_finished = outcome.raised_choice == null

	# The open resolution and its question are set together here, so one exists
	# exactly while the other is pending.
	working_state.pending_choice = outcome.raised_choice
	if outcome.is_finished:
		working_state.open_resolution = null
	else:
		var updated_record: ResolutionRecord = ResolutionRecord.from_dict(record.to_dict())
		updated_record.reported_event_count = outcome.total_event_count
		updated_record.reported_events_fingerprint = _fingerprint_of_events(events)
		updated_record.asked_choice_fingerprints.assign(context.asked_choice_fingerprints())
		working_state.open_resolution = updated_record
	outcome.resulting_state = working_state
	return outcome


func can_pay_cost(record: ResolutionRecord) -> bool:
	# Plain-English implementation:
	# 1. Rebuild a fresh working state from the record's starting state.
	# 2. Ask the context factory for a context over it with no answers.
	# 3. Look up the record's behaviour and return whether it can pay its cost in that
	#    context.
	var working_state: GameState = GameState.from_dict(record.starting_state)
	var no_answers: Array[int] = []
	var context: EffectRunContext = _context_factory.create_context(record, working_state, no_answers)
	return _behaviour_for(record.source).can_pay_cost(context)


func _behaviour_for(source: BehaviourReference) -> CardEffect:
	# Plain-English implementation:
	# 1. Match on the reference's kind:
	#    card effect: the behaviour of effect box effect_index on card card_id;
	#    Artist setup: the setup behaviour of Artist artist_id;
	#    Artist passive: the triggered behaviour of passive passive_index of
	#    Artist artist_id.
	# 2. Assert (and return null) for any kind without a lookup.
	match source.kind:
		BehaviourReference.Kind.CARD_EFFECT:
			return _catalog.card(source.card_id).effects[source.effect_index].behaviour
		BehaviourReference.Kind.ARTIST_SETUP:
			return _catalog.artist(source.artist_id).setup_behaviour
		BehaviourReference.Kind.ARTIST_PASSIVE:
			return _catalog.artist(source.artist_id).passive_triggers[source.passive_index].triggered_behaviour()
	assert(false, "Behaviour kind %d has no lookup." % source.kind)
	return null


## SHA-256 of the events in order: each one's kind, details (keys sorted) and
## private viewer.
func _fingerprint_of_events(events: Array[GameEvent]) -> String:
	# Plain-English implementation:
	# 1. Describe each event, in order, as its kind, its public and private details
	#    with keys sorted, and its private viewer.
	# 2. Return the SHA-256 of those descriptions' bytes as hexadecimal text.
	var described_events: Array = []
	for event: GameEvent in events:
		described_events.append([
			event.kind,
			KeyOrder.sorted_copy(event.public_details),
			KeyOrder.sorted_copy(event.private_details),
			event.private_viewer,
		])
	var hashing: HashingContext = HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(var_to_bytes(described_events))
	return hashing.finish().hex_encode()


func _describe(record: ResolutionRecord) -> String:
	# Plain-English implementation:
	# 1. Name the source by its card id, or by its Artist id when it is not a card effect.
	# 2. Return "<record kind> of <source name> for player index <controlling player>".
	var source_name: StringName = record.source.card_id
	if record.source.kind != BehaviourReference.Kind.CARD_EFFECT:
		source_name = record.source.artist_id
	return "%s of %s for player index %d" % [ResolutionRecord.Kind.keys()[record.kind], source_name, record.controlling_player]
