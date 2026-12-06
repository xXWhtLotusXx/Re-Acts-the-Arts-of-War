class_name SealbrushSpiritMoveEffect
extends CardEffect

## Sealbrush Spirit A: "I move 1 space [adjacent icon]." Cost: "EXHAUST ME".

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. My unit (the card's unit) is on the board and refreshed (rulebook: exhausting an exhausted unit fails).
	assert(false, "not implemented: step 2.3")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Exhaust my unit (EXHAUST ME).
	assert(false, "not implemented: step 2.3")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. If this Spirit is no longer on the board, nothing happens ("I move": ruling R25).
	# 2. Ask me to choose a direction (all four offered: a choice may fail).
	# 3. Move this Spirit 1 space that way; a blocked move fails.
	assert(false, "not implemented: step 2.3")
