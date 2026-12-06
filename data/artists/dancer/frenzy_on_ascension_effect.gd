class_name FrenzyOnAscensionEffect
extends CardEffect

## The Dancer Ascended (PASSIVE): "When I **Ascend**, Place 3 **Frenzy** tokens
## on me, then **Descend** me. I cannot have more than 5 **Frenzy** tokens."

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Not played: this runs when my passive fires.
	assert(false, "not implemented: step 2.4")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Nothing to pay.
	assert(false, "not implemented: step 2.4")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Place up to 3 Frenzy on me, never above 5 on me ("I cannot have more than 5 Frenzy tokens").
	# 2. Then Descend me.
	assert(false, "not implemented: step 2.4")
