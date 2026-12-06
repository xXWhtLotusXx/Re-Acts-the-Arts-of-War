class_name BlockTokenHitModifier
extends HitModifier

## A Block token in the hit zone prevents that one hit and is removed (rulebook;
## ruling R7: one token stops one hit, even when one effect hits twice). Two Block
## tokens in one zone lose only one per hit (ruling R9, to be re-researched before
## the Sculptor in pull request 8).

const BLOCK_TOKEN: StringName = &"block"


func modify_hit(hit: DamageHit, working_state: GameState, events: Array[GameEvent]) -> DamageHit:
	if hit.is_prevented or hit.is_unblockable:
		return hit
	var tokens_in_zone: Dictionary = working_state.board.zone_tokens.get(hit.zone, {})
	var block_count: int = tokens_in_zone.get(BLOCK_TOKEN, 0)
	if block_count <= 0:
		return hit
	if block_count == 1:
		tokens_in_zone.erase(BLOCK_TOKEN)
	else:
		tokens_in_zone[BLOCK_TOKEN] = block_count - 1
	if tokens_in_zone.is_empty():
		working_state.board.zone_tokens.erase(hit.zone)
	var prevented: DamageHit = DamageHit.new()
	prevented.zone = hit.zone
	prevented.attacking_player = hit.attacking_player
	prevented.is_unblockable = hit.is_unblockable
	prevented.is_prevented = true
	var event: GameEvent = GameEvent.new()
	event.kind = GameEvent.Kind.HIT_PREVENTED
	event.public_details = {"zone": hit.zone, "token": BLOCK_TOKEN}
	event.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	events.append(event)
	return prevented
