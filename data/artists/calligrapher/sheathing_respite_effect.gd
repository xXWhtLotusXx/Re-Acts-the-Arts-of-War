class_name SheathingRespiteEffect
extends CardEffect

## Sheathing Respite: "I draw 2 cards, then end my turn." Cost: "DISCARD 1 CARD
## / REMOVE 2 INKS FROM 1 ZONE [target-zone icon]".

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. I hold at least 1 card in hand, and some unit on the board carries 2 or more Ink (ruling R27: the 2 Ink come from one unit).
	assert(false, "not implemented: step 2.3")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Ask me which card in my hand to discard, and discard it (DISCARD 1 CARD).
	# 2. Ask me which unit carrying 2 or more Ink to use, and remove 2 Ink from it (REMOVE 2 INKS FROM 1 ZONE, ruling R27).
	assert(false, "not implemented: step 2.3")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Draw 2 cards (each draw follows the usual draw rules).
	# 2. Then end my turn: the chain finishes, then the End phase runs.
	assert(false, "not implemented: step 2.3")
