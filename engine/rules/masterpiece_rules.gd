@abstract
class_name MasterpieceRules
extends RefCounted

## The shared five-slot Masterpiece zone. Works on the rules' private copy.

## Which progress a PROGRESS_MASTERPIECE option is, under "progress" in its value.
enum Progress {
	PLACE,
	REPLACE,
	SWAP,
	DO_NOTHING,
}

## The PROGRESS_MASTERPIECE question for `player`. Placing into an empty slot is
## required when the player has a card left and a slot is empty; replacing an
## opponent's card and swapping two slots are optional, so those questions also
## offer "do nothing" (rulebook "you may"; ruling R10). Its choice_id is the
## next one, for callers that ask it directly (the phase rules); a card effect
## asks it through its EffectContext, which numbers it in its own run. The state
## is not changed. Null when there is nothing to do.
@abstract func progress_question(working_state: GameState, player: int) -> PendingChoice

## Applies the chosen progress option, then checks both players for completion:
## three of a player's cards adjacent and in order remove themselves and Ascend
## that Artist, unless already Ascended (ruling R21).
@abstract func apply_progress(working_state: GameState, option: ChoiceOption, player: int, events: Array[GameEvent]) -> void
