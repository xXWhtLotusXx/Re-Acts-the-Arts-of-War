class_name FlowingInkEffect
extends CardEffect

## Flowing Ink: "**Ink** any 1 **Artist or Summon**. Move all **Inked Artists
## and Summons** 1 space in the chosen direction simultaneously (if they are
## able to do so)." Cost: "CHOOSE A DIRECTION [direction icon]".

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Always payable.
	assert(false, "not implemented: step 2.3")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Ask me to choose a direction and store it on the slot (CHOOSE A DIRECTION).
	assert(false, "not implemented: step 2.3")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Ask me to choose any 1 Artist or Summon on the board, and place 1 Ink on it (fails if her Ink has run out).
	# 2. Move every Inked Artist and Summon 1 space in the stored direction together, in one shift (ruling R31, OPEN: proposed reading: an Inked unit moves if its destination is on the board and empty or held by an Inked unit that is itself moving; one blocked by the edge or a non-Inked unit stays, and so do Inked units lined up behind it).
	assert(false, "not implemented: step 2.3")
