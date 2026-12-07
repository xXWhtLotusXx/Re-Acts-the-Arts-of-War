class_name SceneVisualEffectPlayer
extends VisualEffectPlayer

## Plays each card effect's own scene, found through the Artists' visuals, in
## that Artist's palette, and the general effects from GENERAL_EFFECT_SCENES in
## the acting Artist's palette. Every scene's root is a PlayedVisualEffect;
## each is stepped by advance() and freed once its time is up.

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
## "card_id/effect_index" -> the palette of the Artist whose card it is.
var _card_effect_palettes: Dictionary[String, EffectPalette] = {}
var _general_effect_scenes: Dictionary[GeneralVisualEffect.Kind, PackedScene] = {}
## The effects playing now, and the milliseconds each has left.
var _playing: Array[PlayedVisualEffect] = []
var _milliseconds_left: Array[int] = []
var _effects_started: Array[String] = []


func _init(visuals: VisualsCatalog, artist_ids: Array[StringName]) -> void:
	# Plain-English implementation:
	# 1. Gather every card effect visual of every listed Artist, keyed by
	#    "card_id/effect_index", with the Artist's palette; report one listed
	#    twice.
	# 2. Load every general effect scene.
	_visuals = visuals
	_artist_ids = artist_ids.duplicate()
	for artist_id: StringName in _artist_ids:
		var artist_visuals: ArtistVisuals = _visuals.artist_visuals(artist_id)
		if artist_visuals == null:
			continue
		for effect_visual: CardEffectVisual in artist_visuals.card_effects:
			var key: String = _key(effect_visual.card_id, effect_visual.effect_index)
			if _card_effect_scenes.has(key):
				push_error("The visual effect for %s is listed twice." % key)
				continue
			_card_effect_scenes[key] = effect_visual.scene
			_card_effect_palettes[key] = artist_visuals.effect_palette
	for kind: GeneralVisualEffect.Kind in GENERAL_EFFECT_SCENES:
		_general_effect_scenes[kind] = load(GENERAL_EFFECT_SCENES[kind]) as PackedScene


func play_card_effect(card_id: StringName, effect_index: int, point: Vector3) -> int:
	# Plain-English implementation:
	# 1. Find the scene; report an error and return 0 when missing.
	# 2. Instance it as a child at the point, start it in its Artist's
	#    palette, keep it with its time left, and record its name. Return
	#    that time.
	var key: String = _key(card_id, effect_index)
	if not _card_effect_scenes.has(key):
		push_error("No visual effect for %s." % key)
		return 0
	return _play(_card_effect_scenes[key], point, _card_effect_palettes[key], key)


func play_general_effect(kind: GeneralVisualEffect.Kind, point: Vector3, acting_palette: EffectPalette) -> int:
	# Plain-English implementation:
	# 1. As play_card_effect, with the general scene for the kind, in the
	#    acting Artist's palette.
	return _play(_general_effect_scenes[kind], point, acting_palette, GeneralVisualEffect.Kind.keys()[kind])


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Advance every playing effect; count its time down, and free it once
	#    its time is up.
	for index: int in range(_playing.size() - 1, -1, -1):
		_playing[index].advance(elapsed_milliseconds)
		_milliseconds_left[index] -= elapsed_milliseconds
		if _milliseconds_left[index] <= 0:
			_playing[index].queue_free()
			_playing.remove_at(index)
			_milliseconds_left.remove_at(index)


func has_card_effect(card_id: StringName, effect_index: int) -> bool:
	# Plain-English implementation:
	# 1. Return whether a scene was gathered for that card effect.
	return _card_effect_scenes.has(_key(card_id, effect_index))


## Every effect started so far, in order ("card_id/effect_index" for a card
## effect, the general kind's name otherwise), for tests and the recording.
func effects_started() -> Array[String]:
	# Plain-English implementation:
	# 1. Return a copy of the names recorded as each effect started.
	return _effects_started.duplicate()


## How many effects are playing now, for tests.
func effects_playing() -> int:
	# Plain-English implementation:
	# 1. Return the number of effects not yet finished.
	return _playing.size()


func _play(scene: PackedScene, point: Vector3, palette: EffectPalette, name_for_record: String) -> int:
	# Plain-English implementation:
	# 1. Instance the scene; report an error and return 0 if its root isn't a
	#    PlayedVisualEffect, or without a palette.
	# 2. Add it at the point, start it in the palette with this play's
	#    variation seed, and keep it with its time left.
	# 3. Record the name and return the time.
	var effect: PlayedVisualEffect = scene.instantiate() as PlayedVisualEffect
	if effect == null:
		push_error("The visual effect %s isn't a PlayedVisualEffect." % name_for_record)
		return 0
	if palette == null:
		push_error("The visual effect %s has no palette to play in." % name_for_record)
		effect.free()
		return 0
	add_child(effect)
	effect.position = point
	# Each play varies by how many effects came before it, so the same match
	# always looks the same while no two plays of an effect match.
	var milliseconds: int = effect.start(palette, hash([name_for_record, _effects_started.size()]))
	_playing.append(effect)
	_milliseconds_left.append(milliseconds)
	_effects_started.append(name_for_record)
	return milliseconds


func _key(card_id: StringName, effect_index: int) -> String:
	# Plain-English implementation:
	# 1. Return "card_id/effect_index".
	return "%s/%d" % [card_id, effect_index]
