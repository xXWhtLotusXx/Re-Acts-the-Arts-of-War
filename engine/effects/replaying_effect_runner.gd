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
	# Plain-English implementation:
	# 1. Rebuild a fresh working state from record.starting_state
	#    (GameState.from_dict), so earlier runs leave no trace.
	# 2. Ask the context factory for a context over that working state and a copy
	#    of record.answers.
	# 3. Look up the behaviour named by record.source in the catalog: for setup,
	#    the Artist's setup behaviour; otherwise the effect box at
	#    record.source.effect_index on the card record.source.card_id.
	# 4. Depending on record.kind: RUNNING_SETUP and the resolving kinds call
	#    resolve(context); PAYING_COST calls pay_cost(context).
	#    Triggers nested inside run in the same context (see the context's verbs).
	# 5. If the context stopped on a question: return an outcome that is not
	#    finished, carries that question, keeps the starting state, and reports
	#    no events.
	# 6. Otherwise return a finished outcome with the working state and only the
	#    events after the first record.reported_event_count events, so each event
	#    is reported exactly once across all runs.
	assert(false, "not implemented: step 1.4")
	return null
