class_name DoubleJumpEffect
extends CardEffect

## The Dancer A: "I **Jump** once in any direction [direction icon]. I then
## **Jump** once again in any direction [direction icon] without backtracking."
## Cost: "EXHAUST ME".

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. My unit (the card's unit) is on the board and refreshed (rulebook: exhausting an exhausted unit fails).
	assert(false, "not implemented: step 2.4")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Exhaust my unit (EXHAUST ME).
	assert(false, "not implemented: step 2.4")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Ask me to choose a direction (all four), and Jump once that way.
	# 2. Ask me to choose a direction again, and Jump once that way. "Without backtracking" (ruling R23): when the first Jump moved me and nothing has moved me since, the direction opposite the first Jump isn't offered; otherwise all four are.
	assert(false, "not implemented: step 2.4")
