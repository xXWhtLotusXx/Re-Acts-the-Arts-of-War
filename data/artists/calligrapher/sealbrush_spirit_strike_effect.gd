class_name SealbrushSpiritStrikeEffect
extends CardEffect

## Sealbrush Spirit B: "If I am **Inked**, I deal 1 damage to the target zone
## [target-zone icon]." Cost: "EXHAUST ME / TARGET AN ADJACENT ZONE [adjacent
## icon]".

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. My unit (the card's unit) is on the board and refreshed (rulebook: exhausting an exhausted unit fails).
	assert(false, "not implemented: step 2.3")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Exhaust this Spirit (EXHAUST ME).
	# 2. Ask me to choose one of the on-board zones adjacent to this Spirit and store it as the slot's target zone (TARGET AN ADJACENT ZONE). The target stays even if the Spirit moves later (FAQ page).
	assert(false, "not implemented: step 2.3")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. If this Spirit is no longer on the board, nothing happens ("I deal": ruling R25).
	# 2. If this Spirit carries no Ink now, at resolution, nothing happens ("If I am Inked"; reference card: "if they're inked at resolution").
	# 3. Otherwise deal 1 damage to the target zone.
	assert(false, "not implemented: step 2.3")
