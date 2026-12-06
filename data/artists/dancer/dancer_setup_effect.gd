class_name DancerSetupEffect
extends CardEffect

## SET UP: "Place 1 **Scale** token in each of my 3 adjacent zones [adjacent
## icon]."

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Always payable: setup has no cost.
	assert(false, "not implemented: step 2.4")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Nothing to pay.
	assert(false, "not implemented: step 2.4")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Find my Artist unit (the Dancer).
	# 2. Place 1 Scale in each zone adjacent to him that is on the board; zones off the board are skipped. (From his star, as the printed "each of my 3 adjacent zones" assumes, that is 3.)
	assert(false, "not implemented: step 2.4")
