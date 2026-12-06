class_name DancingFishJumpEffect
extends CardEffect

## Dancing Fish: "I **Jump** once in the chosen direction [direction icon]. I
## may then spend 1 of the Dancer's **Frenzy** tokens to deal 1 damage to an
## adjacent zone [adjacent icon]." Cost: "EXHAUST ME / CHOOSE A DIRECTION
## [direction icon]".

const MOVES: DancerMoves = preload("res://data/artists/dancer/pieces/dancer_moves.tres")
const EXHAUST_ME: ExhaustMeCost = preload("res://data/shared/exhaust_me_cost.tres")


func can_pay_cost(context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. EXHAUST ME: this Fish is on the board and refreshed (choosing a
	#    direction is always possible).
	return EXHAUST_ME.can_pay(context)


func pay_cost(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Exhaust this Fish (EXHAUST ME).
	# 2. Ask me to choose a direction and store it on the slot (CHOOSE A
	#    DIRECTION).
	EXHAUST_ME.pay(context)
	context.set_chain_direction(context.choose_direction(context.controlling_player(), "Jump which way?"))


func resolve(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. If this Fish is no longer on the board, nothing happens ("I Jump":
	#    ruling R25).
	# 2. Jump this Fish once in the stored direction.
	# 3. If the Fish is still on the board after its Jump, and the Dancer is on
	#    the board carrying at least 1 Frenzy, I may spend 1: ask yes or no; on
	#    yes, remove 1 Frenzy from the Dancer, ask me to choose a zone adjacent to
	#    the Fish (chosen now: "This targets at resolution"), and deal 1 damage
	#    there.
	var fish: int = context.source_unit_id()
	if context.unit(fish) == null:
		return
	context.jump_unit(fish, context.chain_direction())
	var landed: Unit = context.unit(fish)
	var me: int = context.controlling_player()
	var dancer: Unit = context.unit(context.artist_unit_id(me))
	if landed == null or dancer == null or dancer.tokens.get(MOVES.FRENZY, 0) <= 0:
		return
	if not context.choose_yes_or_no(me, "Spend 1 Frenzy to deal 1 damage next to the Fish?"):
		return
	context.remove_tokens_from_unit(dancer.unit_id, MOVES.FRENZY, 1)
	var zone: Vector2i = context.choose_zone(me, context.board().adjacent_zones(landed.zone), "Hit which adjacent zone?")
	context.damage_zones([zone])
