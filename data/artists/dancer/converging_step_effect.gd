class_name ConvergingStepEffect
extends CardEffect

## Converging Step: "Remove up to 7 **Scales** from anywhere on the board. If 3
## or more **Scales** were removed, summon a **Dancing Fish** in the target
## zone [target-zone icon]. If 7 **Scales** were removed, I also draw 1 card."
## Cost: "TARGET ANY 1 ZONE [target-zone icon] CONTAINING A SCALE".

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Some zone on the board holds at least 1 Scale.
	assert(false, "not implemented: step 2.4")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Ask me to choose a zone holding a Scale and store it as the slot's target zone (TARGET ANY 1 ZONE CONTAINING A SCALE).
	assert(false, "not implemented: step 2.4")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Up to 7 times: offer every zone holding a Scale, plus Done; on a pick, remove 1 Scale from it. Scales in the target zone count too.
	# 2. If 3 or more Scales were removed, summon a Dancing Fish in the target zone (first not on the board, ruling R29; fails if occupied or none left).
	# 3. If exactly 7 were removed, I also draw 1 card.
	assert(false, "not implemented: step 2.4")
