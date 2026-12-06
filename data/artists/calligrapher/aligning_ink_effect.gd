class_name AligningInkEffect
extends CardEffect

## Aligning Ink: "**Ink** any 1 **Artist or Summon**. I may remove 2 **Ink**
## from 1 **Artist or Summon** to exhaust it OR remove 3 **Ink** to refresh it.
## (Note: You cannot exhaust something that already exhausted themselves as a
## cost.)"

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Always payable (blank cost bar).
	assert(false, "not implemented: step 2.3")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Nothing to pay.
	assert(false, "not implemented: step 2.3")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Ask me to choose any 1 Artist or Summon on the board, and place 1 Ink on it.
	# 2. Then I may choose one of: remove 2 Ink from a refreshed unit carrying 2 or more to exhaust it; remove 3 Ink from an exhausted unit carrying 3 or more to refresh it; or neither. Either player's units count, and the Ink just placed counts (ruling R30). Units that can't be exhausted or refreshed aren't offered (the card's note: an already exhausted unit can't be exhausted).
	assert(false, "not implemented: step 2.3")
