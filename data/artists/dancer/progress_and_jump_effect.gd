class_name ProgressAndJumpEffect
extends CardEffect

## The Dancer B: "Progress my **Masterpiece**. I **Jump** once in any direction
## [direction icon]." Cost: "EXHAUST ME".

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
	# 1. Progress my Masterpiece (the usual progress question).
	# 2. Ask me to choose a direction (all four), and Jump once that way.
	assert(false, "not implemented: step 2.4")
