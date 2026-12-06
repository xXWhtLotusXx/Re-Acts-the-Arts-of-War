class_name ResolutionOutcome
extends RefCounted

## What one run of a resolution produced: either it finished, or it stopped on a
## question that must be answered before it can be run again. Either way, what
## happened before the end or the question is kept: a re-run from the recorded
## starting state reproduces it exactly, so the table can show the board as it
## stands while the question is open.

var is_finished: bool
## The state after the run's last action (before the question, when stopped).
## When stopped, its pending_choice is the question and its open_resolution is
## the record to keep (reported_event_count raised to total_event_count, the
## reported events and the new question fingerprinted); when finished, both are
## null.
var resulting_state: GameState
## Only events beyond the record's reported_event_count.
var new_events: Array[GameEvent]
## How many events this run produced in total, counted from the start of the
## resolution. The open record in resulting_state already carries it as
## reported_event_count; it is never derived from new_events.
var total_event_count: int
## The question that stopped the run, or null when finished.
var raised_choice: PendingChoice
## True when a re-run did not repeat the run its recorded answers were given in:
## it asked a different question, an answer was out of range or left unused, or
## it did not produce the already-reported events again, exactly. Nothing is applied:
## resulting_state is null and the error names the resolution.
var is_replay_mismatch: bool
