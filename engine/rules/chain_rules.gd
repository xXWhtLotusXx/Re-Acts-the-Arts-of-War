@abstract
class_name ChainRules
extends RefCounted

## The React Chain: who may play what and when, priority, and resolution order.
##
## A PLAY_OR_PASS option's value says which it is under "play_or_pass", with
## the card's effect reference alongside for a play.
## Methods that change the game take the rules' private working state and return
## the state to carry on with. That may be a different object: costs and effects
## run through the effect runner, which builds its own state from a record.

enum PlayOrPass {
	PLAY,
	PASS,
}

## The PLAY_OR_PASS question for `player`: every Intention they could start
## (only the Turn Player, only with an empty chain) or Reaction they could add,
## whose cost they can pay, followed by Pass. Its choice_id is the next one; the
## state is not changed.
@abstract func play_or_pass_question(working_state: GameState, player: int) -> PendingChoice

## Makes `player`'s PLAY_OR_PASS question the pending one.
@abstract func ask_play_or_pass(working_state: GameState, player: int) -> GameState

## Applies the chosen option of a PLAY_OR_PASS question: a pass, or putting the
## chosen effect into the next slot and paying its cost. Carries on until the
## next question, the end of the game, or the end of the Main phase (the Turn
## Player passing on an empty chain: the phase becomes END with nothing pending,
## and the phase rules carry on from there).
@abstract func apply_play_or_pass(working_state: GameState, option: ChoiceOption, player: int, events: Array[GameEvent]) -> GameState

## Carries on after a cost payment or a chain slot's effect, which had stopped on
## a question, has finished on a later answer. `finished_record` is the record
## that was open.
@abstract func resolution_finished(working_state: GameState, finished_record: ResolutionRecord, events: Array[GameEvent]) -> GameState
