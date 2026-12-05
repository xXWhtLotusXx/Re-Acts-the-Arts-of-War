@abstract
class_name PhaseRules
extends RefCounted

## Moves a match through setup and the phases of each turn until something needs
## a player's answer. Methods take the rules' private working state and return the
## state to carry on with (setup behaviours and passives run through the effect
## runner, which builds its own state).

## Chooses the first player (before any setup, ruling R14) and places the
## Artists: the setup steps that come before the Artists' own SETUP text.
@abstract func run_setup(working_state: GameState, setup: MatchSetup, events: Array[GameEvent]) -> GameState

## Advances from wherever the match is until a question is pending or the game is
## over: queued passives first, then the Artists' setup behaviours and opening
## hands, then each turn's start-of-turn, Masterpiece, Draw, Main and End phases.
@abstract func advance_until_question(working_state: GameState, events: Array[GameEvent]) -> GameState

## Applies the Turn Player's answer to the Masterpiece phase's question.
@abstract func apply_masterpiece_progress(working_state: GameState, option: ChoiceOption, events: Array[GameEvent]) -> GameState

## Carries on after an Artist's setup or a queued passive, which had stopped on a
## question, has finished on a later answer.
@abstract func resolution_finished(working_state: GameState, finished_record: ResolutionRecord, events: Array[GameEvent]) -> GameState
