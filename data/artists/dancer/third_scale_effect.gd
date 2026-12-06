class_name ThirdScaleEffect
extends CardEffect

## PASSIVE: "When a zone [zone icon] has 3 **Scales**, immediately remove them,
## then choose to either summon a **Dancing Fish** or deal 1 damage to that
## zone [zone icon]."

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
	# 1. Read the zone from the event that fired the passive.
	# 2. Remove 3 Scales from that zone at once ("immediately remove them").
	# 3. Ask me: summon a Dancing Fish there, or deal 1 damage to that zone. The summon fails in an occupied zone or with no Fish left (printed FAQ; ruling R26).
	assert(false, "not implemented: step 2.4")
