class_name SealbrushSpiritMoveEffect
extends CardEffect

## Sealbrush Spirit A: "I move 1 space [adjacent icon]." Cost: "EXHAUST ME".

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
	# 1. If this Spirit is no longer on the board, nothing happens ("I move":
	#    ruling R25).
	# 2. Ask me to choose a direction (all four offered: a choice may fail).
	# 3. Move this Spirit 1 space that way; a blocked move fails.
	if context.unit(context.source_unit_id()) == null:
		return
	var direction: Direction.Kind = context.choose_direction(context.controlling_player(), "Move which way?")
	context.move_unit(context.source_unit_id(), direction, 1)
