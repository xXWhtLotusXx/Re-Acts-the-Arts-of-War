class_name DetonateInkedSpiritsEffect
extends CardEffect

## The Calligrapher Ascended: "Each **Inked Sealbrush Spirit** deals 1 damage
## to all adjacent zones [adjacent icon]. This does not damage me or my
## **Summons**. Then remove all **Inked Sealbrush Spirits** and **Descend**
## me." Cost: "EXHAUST ME".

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
	# 1. Find every Inked Sealbrush Spirit (a Sealbrush Spirit carrying 1 or more Ink).
	# 2. For each, list its adjacent zones; a zone next to two Inked Spirits is listed twice (two hits, ruling R7).
	# 3. Leave out every zone holding me or one of my Summons ("This does not damage me or my Summons").
	# 4. Deal all those hits in one damage call, so they are simultaneous and can tie (ruling R28, R20).
	# 5. Then remove every Inked Sealbrush Spirit still on the board, and Descend me.
	assert(false, "not implemented: step 2.3")
