@abstract
class_name AnswerPolicy
extends RefCounted

## A fixed, repeatable way to answer whatever question is pending, worked out
## from the state alone, so a scripted game always plays out the same way.

@abstract func answer_for(state: GameState) -> Command
