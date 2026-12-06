class_name DancingFishJumpEffect
extends CardEffect

## Dancing Fish: "I **Jump** once in the chosen direction [direction icon]. I
## may then spend 1 of the Dancer's **Frenzy** tokens to deal 1 damage to an
## adjacent zone [adjacent icon]." Cost: "EXHAUST ME / CHOOSE A DIRECTION
## [direction icon]".

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. My unit (the card's unit) is on the board and refreshed (rulebook: exhausting an exhausted unit fails).
	assert(false, "not implemented: step 2.4")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Exhaust this Fish (EXHAUST ME).
	# 2. Ask me to choose a direction and store it on the slot (CHOOSE A DIRECTION).
	assert(false, "not implemented: step 2.4")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. If this Fish is no longer on the board, nothing happens ("I Jump": ruling R25).
	# 2. Jump this Fish once in the stored direction.
	# 3. If the Dancer carries at least 1 Frenzy, I may spend 1: ask yes or no; on yes, remove 1 Frenzy from the Dancer, ask me to choose a zone adjacent to the Fish (chosen now: "This targets at resolution"), and deal 1 damage there.
	assert(false, "not implemented: step 2.4")
