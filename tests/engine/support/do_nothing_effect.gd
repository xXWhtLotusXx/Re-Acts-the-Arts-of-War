class_name DoNothingEffect
extends CardEffect

## A behaviour with no cost and no effect, for test Artists whose setup must not
## matter.


func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Return true: there is no cost, so it can always be paid.
	return true


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Do nothing: there is no cost to pay.
	pass


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Do nothing: the behaviour has no effect.
	pass
