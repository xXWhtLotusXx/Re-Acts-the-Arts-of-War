class_name PivotingStepEffect
extends CardEffect

## Pivoting Step: "I swap with an adjacent [adjacent icon] **Artist or Summon**
## up to 3 consecutive times. I cannot swap with the same **Artist or Summon**
## twice."

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Always payable (blank cost bar).
	assert(false, "not implemented: step 2.4")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Nothing to pay.
	assert(false, "not implemented: step 2.4")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Up to 3 times: offer every unit adjacent to me that I haven't swapped with during this card, plus Done; on a pick, swap with it ("I cannot swap with the same Artist or Summon twice").
	# 2. Each swap leaves 1 Scale only in the zone I swapped out of (ruling R26, through my passive).
	assert(false, "not implemented: step 2.4")
