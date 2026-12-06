class_name ExhaustMeCost
extends Resource

## The printed cost "EXHAUST ME": the unit whose Ability card this is exhausts
## itself. Shared by every Artist's cards; card effects hold the one instance in
## data/shared/exhaust_me_cost.tres as a constant, so it keeps nothing between
## calls (no variables).


func can_pay(context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. The card's unit is on the board and refreshed (rulebook: exhausting an
	#    exhausted unit fails).
	var me: Unit = context.unit(context.source_unit_id())
	return me != null and not me.is_exhausted


func pay(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Exhaust the card's unit.
	context.exhaust_unit(context.source_unit_id())
