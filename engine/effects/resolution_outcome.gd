class_name ResolutionOutcome
extends RefCounted

## What one run of a resolution produced: either it finished (with the resulting
## state and its new events), or it stopped on a question that must be answered
## before it can be run again.

var is_finished: bool
## The state after the run when finished; the unchanged starting state when stopped.
var resulting_state: GameState
## Only events beyond those already reported by earlier runs of this resolution.
var new_events: Array[GameEvent]
## The question that stopped the run, or null when finished.
var raised_choice: PendingChoice
