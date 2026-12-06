class_name ChoiceOption
extends RefCounted

## One answer a player may give to a question. `value` describes it in plain data
## (for example {"zone": Vector2i(3, 4)} or {"card_id": &"calligrapher.flowing_ink",
## "effect_index": 0}) so the debug log formatter can print it by value; commands
## still refer to options by index.

var value: Dictionary
## Short readable description for phones and logs, for example "Pass".
var description: String


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return {"description", "value"} with value's keys sorted.
	return {
		"description": description,
		"value": KeyOrder.sorted_copy(value),
	}


static func from_dict(data: Dictionary) -> ChoiceOption:
	# Plain-English implementation:
	# 1. Copy both fields (value deep-copied); a missing key stops with a script error.
	var option: ChoiceOption = ChoiceOption.new()
	option.description = data["description"]
	option.value = (data["value"] as Dictionary).duplicate(true)
	return option
