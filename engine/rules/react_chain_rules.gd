class_name ReactChainRules
extends ChainRules

## React Chain rules per the rulebook and ruling Q1.

var _catalog: CardCatalog
var _effect_runner: EffectRunner


func _init(catalog: CardCatalog, effect_runner: EffectRunner) -> void:
	_catalog = catalog
	_effect_runner = effect_runner


func play_or_pass_question(working_state: GameState, player: int) -> PendingChoice:
	# Plain-English implementation:
	# 1. Collect candidate effects in a fixed order: the player's hand in hand
	#    order, then their Ability cards in definition order, each effect box in
	#    card order.
	# 2. Keep an effect when:
	#    - Intention: player is the Turn Player and the chain is empty;
	#    - Reaction: the chain is not empty, not resolving, and not full;
	#    - and its behaviour's can_pay_cost(context) is true.
	# 3. Options: each kept effect as {"card_id", "effect_index", "unit_id"},
	#    then Pass last. When the chain is empty, "Pass" means "end my Main phase".
	# 4. Return a PLAY_OR_PASS PendingChoice with a fresh choice_id.
	assert(false, "not implemented: step 1.3")
	return null


func apply_play_or_pass(working_state: GameState, option: ChoiceOption, player: int, events: Array[GameEvent]) -> void:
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
	assert(false, "not implemented: step 1.3")
