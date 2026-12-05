class_name ReplayingEffectRunner
extends EffectRunner

## Runs a resolution by re-running it from its starting state with every answer
## recorded so far (the step 1.4 decision). Paused functions are never saved, so
## the whole in-progress state is plain data that can be saved and restored.

var _catalog: CardCatalog
var _context_factory: EffectContextFactory


func _init(catalog: CardCatalog, context_factory: EffectContextFactory) -> void:
	_catalog = catalog
	_context_factory = context_factory


func run(record: ResolutionRecord) -> ResolutionOutcome:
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
	# Fewer events than were already reported means this re-run diverged too;
	# carrying on would lower the count and report events twice later.
	if context.found_replay_mismatch() or events.size() < record.reported_event_count:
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
		updated_record.asked_choice_fingerprints.assign(context.asked_choice_fingerprints())
		working_state.open_resolution = updated_record
	outcome.resulting_state = working_state
	return outcome


func _behaviour_for(source: BehaviourReference) -> CardEffect:
	match source.kind:
		BehaviourReference.Kind.CARD_EFFECT:
			return _catalog.card(source.card_id).effects[source.effect_index].behaviour
		BehaviourReference.Kind.ARTIST_SETUP:
			return _catalog.artist(source.artist_id).setup_behaviour
		BehaviourReference.Kind.ARTIST_PASSIVE:
			return _catalog.artist(source.artist_id).passive_triggers[source.passive_index].triggered_behaviour()
	assert(false, "Behaviour kind %d has no lookup." % source.kind)
	return null


func _describe(record: ResolutionRecord) -> String:
	var source_name: StringName = record.source.card_id
	if record.source.kind != BehaviourReference.Kind.CARD_EFFECT:
		source_name = record.source.artist_id
	return "%s of %s for player index %d" % [ResolutionRecord.Kind.keys()[record.kind], source_name, record.controlling_player]
