class_name BlockTokenHitModifier
extends HitModifier

## A Block token in the hit zone prevents that one hit and is removed (rulebook;
## ruling R7: one token stops one hit, even when one effect hits twice). Two Block
## tokens in one zone lose only one per hit (ruling R9, to be re-researched before
## the Sculptor in pull request 8).

const BLOCK_TOKEN: StringName = &"block"


func modify_hit(hit: DamageHit, working_state: GameState, events: Array[GameEvent]) -> DamageHit:
	# Plain-English implementation:
	# 1. If the hit is already prevented or is unblockable, return it unchanged.
	# 2. If the hit zone holds no Block token, return it unchanged.
	# 3. Otherwise remove exactly one Block token from that zone in working_state,
	#    record a HIT_PREVENTED event naming the zone, and return the hit marked
	#    as prevented.
	assert(false, "not implemented: step 1.5")
	return null
