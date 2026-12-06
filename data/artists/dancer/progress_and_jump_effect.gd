class_name ProgressAndJumpEffect
extends CardEffect

## The Dancer B: "Progress my **Masterpiece**. I **Jump** once in any direction
## [direction icon]." Cost: "EXHAUST ME".

const MOVES: DancerMoves = preload("res://data/artists/dancer/pieces/dancer_moves.tres")
const EXHAUST_ME: ExhaustMeCost = preload("res://data/shared/exhaust_me_cost.tres")


func can_pay_cost(context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. EXHAUST ME: my unit (the card's unit) is on the board and refreshed.
	return EXHAUST_ME.can_pay(context)


func pay_cost(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Exhaust my unit (EXHAUST ME).
	EXHAUST_ME.pay(context)


func resolve(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Progress my Masterpiece (the usual progress question).
	# 2. If I am no longer on the board, nothing more happens.
	# 3. Ask me to choose a direction (all four), and Jump once that way.
	context.progress_masterpiece(context.controlling_player())
	if context.unit(context.source_unit_id()) == null:
		return
	MOVES.jump_in_a_chosen_direction(context, context.source_unit_id(), Direction.all_in_order())
