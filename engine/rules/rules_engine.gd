@abstract
class_name RulesEngine
extends RefCounted

## The whole game's rules behind one interface. Pure: both methods return a new
## state inside the StepResult and never change a state they are given.

## Chooses the first player, runs both players' setup, deals opening hands, and
## stops at the first question.
@abstract func start_match(setup: MatchSetup) -> StepResult

## Applies one answer to the pending question and runs the rules until the next
## question or the end of the game. An invalid answer is rejected and an
## unchanged copy of the state comes back.
@abstract func apply_answer(state: GameState, answer: Command) -> StepResult
