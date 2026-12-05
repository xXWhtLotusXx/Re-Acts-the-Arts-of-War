@abstract
class_name MasterpieceRules
extends RefCounted

## The shared five-slot Masterpiece zone. Works on the rules' private copy.

## The PROGRESS_MASTERPIECE question for `player`. Placing into an empty slot is
## required when the player has a card left and a slot is empty; replacing an
## opponent's card and swapping two slots are optional, so those questions also
## offer "do nothing" (rulebook "you may"; ruling R10).
@abstract func progress_question(working_state: GameState, player: int) -> PendingChoice

## Applies the chosen progress option, then checks for completion: three of the
## player's cards adjacent and in order remove themselves and Ascend the Artist,
## unless already Ascended.
@abstract func apply_progress(working_state: GameState, option: ChoiceOption, player: int, events: Array[GameEvent]) -> void
