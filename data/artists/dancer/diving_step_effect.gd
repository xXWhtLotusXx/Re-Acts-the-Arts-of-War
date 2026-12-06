class_name DivingStepEffect
extends CardEffect

## Diving Step: "I move to an unoccupied zone [zone icon] in my row or column.
## This movement is not blocked by other **Artists and Summons**. (Note: This
## drops scale tokens in every zone [zone icon] I've passed through.)"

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
	# 1. Ask me to choose an unoccupied zone in my row or column (reading order), chosen now (ruling R13).
	# 2. Teleport me there along the row or column: other units don't block it, and I enter only the destination (ruling R24).
	# 3. My passive then leaves a Scale in the zone I left and every zone I passed (ruling R24, R34).
	assert(false, "not implemented: step 2.4")
