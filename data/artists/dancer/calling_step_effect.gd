class_name CallingStepEffect
extends CardEffect

## Calling Step: "Choose another **Artist or Summon** in my row or column and
## make it **Jump** once towards me. I **Jump** once in any direction
## [direction icon]."

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Always payable (blank cost bar).
	assert(false, "not implemented: step 2.4")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Nothing to pay.
	assert(false, "not implemented: step 2.4")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Ask me to choose another Artist or Summon in my row or column (unit-id order).
	# 2. That unit Jumps once towards me; if it was next to me it jumps over me to the first empty zone beyond (reference card: "possibly throwing them over himself"); a Jump with nowhere to land fails.
	# 3. Then ask me to choose a direction (all four), and I Jump once that way.
	assert(false, "not implemented: step 2.4")
