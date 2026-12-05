@abstract
class_name PhaseRules
extends RefCounted

## Moves a match through setup and the phases of each turn until something needs
## a player's answer. Works on the rules' private copy of the state.

## Chooses the first player (before any setup, ruling R14), places the Artists
## and shuffles the decks: the setup steps that never ask a question.
@abstract func run_setup(working_state: GameState, setup: MatchSetup, events: Array[GameEvent]) -> void

## Advances from wherever the match is until a question is pending or the game is
## over: the Artists' setup behaviours and opening hands, then each turn's
## start-of-turn effects, Masterpiece, Draw, Main and End phases.
@abstract func advance_until_question(working_state: GameState, events: Array[GameEvent]) -> void
