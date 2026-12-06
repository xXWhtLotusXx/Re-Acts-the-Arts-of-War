class_name InkEveryUnitEffect
extends CardEffect

## The Calligrapher A: "I **Ink** every single **Artist and Summon** on the
## board, including my opponent's **Artists and Summons**." Cost: "EXHAUST ME".
## The Calligrapher Ascended A: "I **Ink** every single **Artist and Summon**
## on the board, including my opponent's **Artists and Summons**." Cost:
## "EXHAUST ME".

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
	# 1. Place 1 Ink on every Artist and Summon on the board, both players' ("including my opponent's").
	# 2. Order when Ink may run short: OPEN, ruling R32. Proposed: the Calligrapher's player picks the order one unit at a time; until decided, unit-id order.
	# 3. Each placement stops being possible once her 20 Ink are all on the board (ruling R18); the rest simply fail.
	assert(false, "not implemented: step 2.3")
