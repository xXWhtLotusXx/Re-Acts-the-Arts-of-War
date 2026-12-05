@abstract
class_name DeckRules
extends RefCounted

## Drawing cards: the one place the hand limit and the empty-deck loss live, for
## opening hands, the Draw phase and card effects alike. Works on the rules'
## private copy of the state.

## Draws one card for `player`. Returns true if a card was drawn. A draw at the
## hand limit fails (rulebook); drawing from an empty deck loses the game. An
## Artist without a deck never loses (ruling R4): the draw is recorded as
## DRAW_REPLACED for their passive to act on. Failures and the loss are recorded
## in `events` too.
@abstract func draw_card(working_state: GameState, player: int, events: Array[GameEvent]) -> bool
