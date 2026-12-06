class_name GoldenReplay
extends Resource

## A recorded scripted game: how it was set up and exactly how it went. Saved as
## a .tres beside the tests; every later change to the engine or the cards must
## still play the same game, or record a new one on purpose (see
## tools/golden_replay/README.md).

@export var player_one_artist_id: StringName
@export var player_two_artist_id: StringName
@export var random_seed: int
@export var first_player_selection: RuleSettings.FirstPlayerSelection
@export var answers_given: int
## Answers the engine rejected; the game stops at the first. Always 0 in a good
## recording.
@export var rejected_answers: int
@export var outcome: GameState.Outcome
## SHA-256 (hex) over every step's StepResult.fingerprint(), in order: one value
## that changes if any step's state, events or question changes.
@export var steps_sha256: String
## Every effect box played during the game, as "<card id> effect <index>",
## each once, sorted: what the game guards.
@export var effects_played: Array[String]
## The readable command log (CommandLogFormatter), so a difference can be read.
@export_multiline var command_log: String
