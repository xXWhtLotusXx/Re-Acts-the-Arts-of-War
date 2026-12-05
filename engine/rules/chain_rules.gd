@abstract
class_name ChainRules
extends RefCounted

## The React Chain: who may play what and when, priority, and resolution order.
## Works on the rules' private copy of the state.

## Builds the PLAY_OR_PASS question for `player`: every Intention they could
## start (only the Turn Player, only with an empty chain) or Reaction they could
## add, whose cost they can pay, followed by Pass.
@abstract func play_or_pass_question(working_state: GameState, player: int) -> PendingChoice

## Applies the chosen option of a PLAY_OR_PASS question: either a pass, or putting
## the chosen effect into the next slot and starting its cost payment.
@abstract func apply_play_or_pass(working_state: GameState, option: ChoiceOption, player: int, events: Array[GameEvent]) -> void
