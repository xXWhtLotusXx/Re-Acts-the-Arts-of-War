class_name ClosingInkEffect
extends CardEffect

## Closing Ink: "**Ink** any 1 **Artist or Summon**. I may remove 1 **Ink**
## from 1 **Artist or Summon** to move it 1 space in the chosen direction
## [direction icon] OR remove 3 **ink** to move it 2 spaces in the chosen
## direction [direction icon]." Cost: "CHOOSE A DIRECTION [direction icon]".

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
	# 1. Ask me to choose any 1 Artist or Summon on the board, and place 1 Ink on it.
	# 2. Then I may choose one of: remove 1 Ink from a unit carrying 1 or more to move it 1 space in the stored direction; remove 3 Ink from a unit carrying 3 or more to move it 2 spaces in the stored direction (it goes as far as it can, ruling R16); or neither.
	assert(false, "not implemented: step 2.3")
