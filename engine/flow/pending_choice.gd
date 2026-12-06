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
	CHOOSE_CARD,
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
	var saved_options: Array[Dictionary] = []
	for option: ChoiceOption in options:
		saved_options.append(option.to_dict())
	return {
		"answering_player": answering_player,
		"choice_id": choice_id,
		"kind": kind,
		"options": saved_options,
		"prompt": prompt,
	}


static func from_dict(data: Dictionary) -> PendingChoice:
	# Plain-English implementation:
	# 1. Copy every field, rebuilding options; a missing key stops with a script error.
	var choice: PendingChoice = PendingChoice.new()
	choice.answering_player = data["answering_player"]
	choice.choice_id = data["choice_id"]
	choice.kind = data["kind"]
	for saved_option: Dictionary in data["options"]:
		choice.options.append(ChoiceOption.from_dict(saved_option))
	choice.prompt = data["prompt"]
	return choice
