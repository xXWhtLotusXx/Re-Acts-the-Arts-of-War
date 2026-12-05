class_name PendingChoice
extends RefCounted

## The one question the engine is waiting on: who must answer, what kind of
## question it is, and every answer they may give, in a fixed order.
##
## Zone, unit and direction questions list every option a player could declare,
## including ones that will fail, because a player may deliberately make an
## effect fail (rulebook). Only cost rules remove options.

enum Kind {
	PLAY_OR_PASS,
	PROGRESS_MASTERPIECE,
	CHOOSE_ZONE,
	CHOOSE_UNIT,
	CHOOSE_DIRECTION,
	CHOOSE_NUMBER,
	CHOOSE_YES_OR_NO,
	## Repeated for "any number" and "up to N" choices: each answer picks one
	## more item or says done, so option lists stay small.
	PICK_ONE_OR_DONE,
}

var choice_id: int
var answering_player: int
var kind: Kind
## Plain-English question for phones and logs.
var prompt: String
var options: Array[ChoiceOption]


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return every field, keys sorted, options as their to_dict() in order.
	assert(false, "not implemented: step 1.2")
	return {}


static func from_dict(data: Dictionary) -> PendingChoice:
	# Plain-English implementation:
	# 1. Copy every field, rebuilding options; assert on a missing key.
	assert(false, "not implemented: step 1.2")
	return null
