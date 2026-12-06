@abstract
class_name EffectRunContext
extends EffectContext

## An EffectContext that also reports how its run went. Card effects only ever see
## the EffectContext side; the effect runner reads this side once the behaviour
## returns.

## The question this run stopped on, or null when it ran to the end.
@abstract func stopped_on_choice() -> PendingChoice

## Every event this run produced, in order, including those earlier runs reported.
@abstract func produced_events() -> Array[GameEvent]

## A fingerprint of every question this run asked, in order, the one it stopped
## on included.
@abstract func asked_choice_fingerprints() -> Array[String]

## True when this run asked a different question than the one a recorded answer
## was given to, a recorded answer was out of range for its question, or (once
## the behaviour has returned without stopping) answers were left unused.
@abstract func found_replay_mismatch() -> bool
