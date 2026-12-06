class_name PlaceScalesBehindEffect
extends CardEffect

## PASSIVE: "Whenever I move or am moved, place a **Scale** token in every zone
## [zone icon] I move out of, jump over, or pass through."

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
	# 1. Read the movement that fired the passive (the triggering event).
	# 2. Place 1 Scale in the zone I left and 1 in every zone I jumped over or passed through (ruling R1, R24, R34); for a swap, only in the zone I left (ruling R26).
	assert(false, "not implemented: step 2.4")
