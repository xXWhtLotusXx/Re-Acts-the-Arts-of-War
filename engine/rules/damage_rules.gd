@abstract
class_name DamageRules
extends RefCounted

## Applies hits to zones. Works on the rules' private copy of the state.

## Passes the hit through every hit modifier, then applies what's left: nothing
## in an empty zone, removal for a summon, one damage for an Artist.
@abstract func resolve_hit(hit: DamageHit, working_state: GameState, events: Array[GameEvent]) -> void

## Sets the outcome once all hits of one effect step have landed: a player with 3
## damage loses; both at once is a tie.
@abstract func settle_game_end(working_state: GameState, events: Array[GameEvent]) -> void
