class_name ProgressAndSummonSpiritEffect
extends CardEffect

## The Calligrapher B: "Progress my **Masterpiece**. I summon a **Sealbrush
## Spirit** in an adjacent zone [adjacent icon]." Cost: "EXHAUST ME".
## The Calligrapher Ascended B: "Progress my **Masterpiece**. I summon a
## **Sealbrush Spirit** in an adjacent zone [adjacent icon]." Cost: "EXHAUST
## ME".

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
	# 1. Progress my Masterpiece (the usual progress question).
	# 2. Ask me to choose a zone adjacent to me, chosen now at resolution (ruling R13).
	# 3. Summon the first Sealbrush Spirit not on the board (ruling R29) there; it fails if the zone is occupied or none is left.
	assert(false, "not implemented: step 2.3")
