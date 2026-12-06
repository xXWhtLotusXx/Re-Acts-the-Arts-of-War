class_name DoubleJumpEffect
extends CardEffect

## The Dancer A: "I **Jump** once in any direction [direction icon]. I then
## **Jump** once again in any direction [direction icon] without backtracking."
## Cost: "EXHAUST ME".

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
	# 1. If I am not on the board, nothing happens.
	# 2. Ask me to choose a direction (all four), work out where that Jump will
	#    land, and Jump once that way.
	# 3. If I am no longer on the board, nothing more happens.
	# 4. Ask me to choose a direction again, and Jump once that way. "Without
	#    backtracking" (ruling R23): when I stand exactly where the first Jump
	#    landed me, the direction opposite it isn't offered. If the first Jump
	#    failed, or something moved me after it (a passive, say), all four are
	#    offered, "as he is no longer backtracking".
	var me: int = context.source_unit_id()
	var before: Unit = context.unit(me)
	if before == null:
		return
	var first: Direction.Kind = context.choose_direction(context.controlling_player(), "Jump which way?")
	var landing: Vector2i = MOVES.landing_zone_of_a_jump(context, before.zone, first)
	var landed_somewhere: bool = context.jump_unit(me, first)
	var after: Unit = context.unit(me)
	if after == null:
		return
	var second_choices: Array[Direction.Kind] = Direction.all_in_order()
	if landed_somewhere and after.zone == landing:
		second_choices.erase(MOVES.opposite_of(first))
	MOVES.jump_in_a_chosen_direction(context, me, second_choices)
