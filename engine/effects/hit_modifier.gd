@abstract
class_name HitModifier
extends RefCounted

## Something that steps in between "a hit is about to land" and "the hit lands",
## and may prevent or change it: Block tokens now; the Holy Shield, the Tattooist,
## unblockable damage and Claybuds in later pull requests. Every hit passes through
## every active modifier, then whatever is left is applied (one way to change damage).

## Returns the hit after this modifier's effect. `working_state` is the rules'
## private copy; a modifier may change it (for example removing the Block token it
## used) and records what it did in `events`.
@abstract func modify_hit(hit: DamageHit, working_state: GameState, events: Array[GameEvent]) -> DamageHit
