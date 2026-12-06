class_name CalligrapherSetupEffect
extends CardEffect

## SET UP: "Summon a **Sealbrush Spirit** in a zone adjacent [adjacent icon] to
## me."

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Always payable: setup has no cost.
	assert(false, "not implemented: step 2.3")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Nothing to pay.
	assert(false, "not implemented: step 2.3")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Find my Artist unit (the Calligrapher).
	# 2. Ask me to choose one of the on-board zones adjacent to her, in Direction order (occupied ones are offered too: a choice may fail, rulebook).
	# 3. Summon the first Sealbrush Spirit not on the board, in colour order blue, green, purple, yellow (ruling R29), in that zone; an occupied zone makes the summon fail.
	assert(false, "not implemented: step 2.3")
