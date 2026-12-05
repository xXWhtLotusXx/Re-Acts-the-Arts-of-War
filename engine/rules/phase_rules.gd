@abstract
class_name PhaseRules
extends RefCounted

## Moves a match through setup and the phases of each turn until something needs
## a player's answer. Works on the rules' private copy of the state.

## Chooses the first player (before any setup, ruling R14), runs each Artist's
## setup, and deals 4 cards to each player with a deck.
@abstract func run_setup(working_state: GameState, setup: MatchSetup, events: Array[GameEvent]) -> void

## Advances phases from wherever the match is until a question is pending or the
## game is over: start-of-turn effects, Masterpiece, Draw, Main, End.
@abstract func advance_until_question(working_state: GameState, events: Array[GameEvent]) -> void
