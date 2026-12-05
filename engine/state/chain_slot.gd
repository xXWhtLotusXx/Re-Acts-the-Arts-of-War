class_name ChainSlot
extends RefCounted

## One card on the React Chain. The target zone and direction chosen when the
## cost was paid live here, and effects read them when they resolve, so a target
## that moves away before resolution is missed (rulebook), and later Artists can
## re-target or replace a slot's card (Fortune Teller, pull request 10).

var index: int
var owner_player: int
var source: EffectReference
var has_target_zone: bool
var target_zone: Vector2i
var has_direction: bool
var direction: Direction.Kind
## Fortune Teller face-down cards (ruling R6); always false until pull request 10.
var is_face_down: bool


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return every field, keys sorted, with `source` as its own to_dict().
	assert(false, "not implemented: step 1.1")
	return {}


static func from_dict(data: Dictionary) -> ChainSlot:
	# Plain-English implementation:
	# 1. Copy every field, rebuilding `source` with EffectReference.from_dict.
	assert(false, "not implemented: step 1.1")
	return null
