class_name SceneVisualEffectPlayer
extends VisualEffectPlayer

## Plays each card effect's own scene, found through the Artists' visuals, and
## the general effects from GENERAL_EFFECT_SCENES. Every scene's root is a
## PlayedVisualEffect; each is freed once it has finished.

const GENERAL_EFFECT_SCENES: Dictionary[GeneralVisualEffect.Kind, String] = {
	GeneralVisualEffect.Kind.DAMAGE_HIT: "res://table/effects/damage_hit.tscn",
	GeneralVisualEffect.Kind.BLOCK_SHATTER: "res://table/effects/block_shatter.tscn",
	GeneralVisualEffect.Kind.HIT_ON_EMPTY_ZONE: "res://table/effects/hit_on_empty_zone.tscn",
	GeneralVisualEffect.Kind.SUMMON_APPEAR: "res://table/effects/summon_appear.tscn",
	GeneralVisualEffect.Kind.SUMMON_VANISH: "res://table/effects/summon_vanish.tscn",
	GeneralVisualEffect.Kind.MASTERPIECE_COMPLETED: "res://table/effects/masterpiece_completed.tscn",
	GeneralVisualEffect.Kind.ASCEND: "res://table/effects/ascend.tscn",
	GeneralVisualEffect.Kind.DESCEND: "res://table/effects/descend.tscn",
}

var _visuals: VisualsCatalog
var _artist_ids: Array[StringName]
## "card_id/effect_index" -> its scene, gathered from every Artist's visuals.
var _card_effect_scenes: Dictionary[String, PackedScene] = {}
var _general_effect_scenes: Dictionary[GeneralVisualEffect.Kind, PackedScene] = {}


func _init(visuals: VisualsCatalog, artist_ids: Array[StringName]) -> void:
	# Plain-English implementation:
	# 1. Gather every card effect visual of every listed Artist, keyed by
	#    "card_id/effect_index"; report one listed twice.
	# 2. Load every general effect scene.
	assert(false, "not implemented: step 4.4")


func play_card_effect(card_id: StringName, effect_index: int, point: Vector3, owner_player: int) -> int:
	# Plain-English implementation:
	# 1. Find the scene; report an error and return 0 when missing.
	# 2. Instance it as a child at the point, start it for the owner, keep it
	#    with its time left, and record its name. Return that time.
	assert(false, "not implemented: step 4.4")
	return 0


func play_general_effect(kind: GeneralVisualEffect.Kind, point: Vector3) -> int:
	# Plain-English implementation:
	# 1. As play_card_effect, with the general scene for the kind (no owner).
	assert(false, "not implemented: step 4.4")
	return 0


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Advance every playing effect; count its time down, and free it once
	#    its time is up.
	assert(false, "not implemented: step 4.4")


func has_card_effect(card_id: StringName, effect_index: int) -> bool:
	# Plain-English implementation:
	# 1. Return whether a scene was gathered for that card effect.
	assert(false, "not implemented: step 4.4")
	return false


## Every effect started so far, in order ("card_id/effect_index" for a card
## effect, the general kind's name otherwise), for tests and the recording.
func effects_started() -> Array[String]:
	# Plain-English implementation:
	# 1. Return a copy of the names recorded as each effect started.
	assert(false, "not implemented: step 4.4")
	return []
