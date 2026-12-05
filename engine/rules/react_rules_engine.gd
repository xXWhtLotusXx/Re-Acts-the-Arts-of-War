class_name ReactRulesEngine
extends RulesEngine

## The Re;ACT rules. Every collaborator is an interface passed in from the
## composition root.

var _catalog: CardCatalog
var _phase_rules: PhaseRules
var _chain_rules: ChainRules
var _masterpiece_rules: MasterpieceRules
var _effect_runner: EffectRunner


func _init(
		catalog: CardCatalog,
		phase_rules: PhaseRules,
		chain_rules: ChainRules,
		masterpiece_rules: MasterpieceRules,
		effect_runner: EffectRunner) -> void:
	_catalog = catalog
	_phase_rules = phase_rules
	_chain_rules = chain_rules
	_masterpiece_rules = masterpiece_rules
	_effect_runner = effect_runner


func start_match(setup: MatchSetup) -> StepResult:
	# Plain-English implementation:
	# 1. Build an empty GameState: board, empty chain (capacity 5), empty
	#    Masterpiece zone, a SeededRandomNumberGenerator from setup.random_seed, and a
	#    PlayerState per player from their ArtistDefinition (deck from the deck
	#    card ids and copies, Masterpiece supply [0, 1, 2]).
	# 2. Ask the phase rules to run setup, then to advance until the first question.
	# 3. Return a StepResult with that state, the events, and no rejection.
	assert(false, "not implemented: step 1.2")
	return null


func apply_answer(state: GameState, answer: Command) -> StepResult:
	# Plain-English implementation:
	# 1. Reject without copying when: the game is over; answer.player is not the
	#    pending question's answering player; answer.choice_id is not the pending
	#    question's id; or option_index is outside its options. The result
	#    carries the original state, no events, and the rejection reason.
	# 2. Otherwise copy the state and work only on the copy.
	# 3. If a resolution is open (paying a cost, resolving an effect or a setup,
	#    or a trigger), append the answer to its record and run it again with the
	#    effect runner (there is only ever one open resolution; triggers fired
	#    inside it run in the same re-run):
	#    - stopped on a new question: keep its state (what happened before the
	#      question) and new events, set the record's reported_event_count to the
	#      outcome's total_event_count, store the record as open_resolution and
	#      the question as pending, and return;
	#    All of these change only the private copy, which is returned as one new
	#    state, so the count, the open record and the pending question always
	#    change together; a rejected answer changes none of them.
	#    - finished: keep its state and new events, set open_resolution to null,
	#      and carry on (next chain slot down, chain cleared, next setup, ...).
	# 4. Otherwise route by question kind: PLAY_OR_PASS to the chain rules,
	#    PROGRESS_MASTERPIECE to the Masterpiece rules.
	# 5. Ask the phase rules to advance until the next question.
	# 6. Return the copy, this step's events, and no rejection.
	assert(false, "not implemented: step 1.2")
	return null
