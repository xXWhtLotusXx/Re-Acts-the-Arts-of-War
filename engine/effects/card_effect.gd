@abstract
class_name CardEffect
extends Resource

## The behaviour behind one printed effect box. A small code-only Resource that
## holds no data of its own: loaded Resources are shared, so it must keep nothing
## between calls. Subclasses declare no variables at all, exported or not (only
## constants); pull request 2 adds a scan guard that enforces this. It reaches the game only through the EffectContext it is given,
## and must be deterministic: the same starting state and answers always produce
## the same result, because resolutions are re-run with recorded answers.

## Whether the printed cost could be paid right now. Decides whether this effect
## appears among the player's options.
@abstract func can_pay_cost(context: EffectContext) -> bool

## Pays the printed cost: choose the target zone or direction, exhaust a unit,
## remove tokens, and so on. Runs as soon as the card is played (rulebook).
@abstract func pay_cost(context: EffectContext) -> void

## Carries out the effect text when the chain reaches this card.
@abstract func resolve(context: EffectContext) -> void
