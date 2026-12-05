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
	# 3. Look up the behaviour by record.source.kind:
	#    CARD_EFFECT    -> the effect box at effect_index on card card_id;
	#    ARTIST_SETUP   -> the setup behaviour of artist artist_id;
	#    ARTIST_PASSIVE -> the triggered behaviour of passive passive_index of
	#                      artist artist_id.
	# 4. PAYING_COST calls pay_cost(context); every other kind calls
	#    resolve(context). Triggers nested inside run in the same context.
	# 5. Either way, the outcome's state is the working state as it stands after
	#    the last action that happened (before the question, when stopped): the
	#    re-run reproduces it exactly, so keeping it is safe and lets the table
	#    show the board while a question is open.
	# 6. The outcome's new_events are only this run's events at positions from
	#    record.reported_event_count onward (the re-run produces the earlier ones
	#    again; they were already reported). total_event_count is the number of
	#    events this run produced in all; the caller stores it as the record's
	#    reported_event_count.
	# 7. If the context stopped on a question, the outcome is not finished and
	#    carries that question; otherwise it is finished.
	assert(false, "not implemented: step 1.4")
	return null
