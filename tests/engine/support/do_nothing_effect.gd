class_name DoNothingEffect
extends CardEffect

## A behaviour with no cost and no effect, for test Artists whose setup must not
## matter.


func can_pay_cost(_context: EffectContext) -> bool:
	return true


func pay_cost(_context: EffectContext) -> void:
	pass


func resolve(_context: EffectContext) -> void:
	pass
