@abstract
class_name DamageRules
extends RefCounted

## Applies hits to zones and decides when the game is over. Works on the rules'
## private copy of the state. Every way of ending the game goes through here, so
## the outcome, phase, pending question and GAME_ENDED event always agree.

## Passes the hit through every hit modifier, then applies what's left: nothing
## in an empty zone, removal for a summon, one damage for an Artist.
@abstract func resolve_hit(hit: DamageHit, working_state: GameState, events: Array[GameEvent]) -> void

## Sets the outcome once all hits of one effect step have landed: a player with 3
## damage loses; both at once is a tie.
@abstract func settle_game_end(working_state: GameState, events: Array[GameEvent]) -> void

## Ends the game with `losing_player` losing outright (for example drawing from
## an empty deck).
@abstract func declare_loss(working_state: GameState, losing_player: int, events: Array[GameEvent]) -> void
