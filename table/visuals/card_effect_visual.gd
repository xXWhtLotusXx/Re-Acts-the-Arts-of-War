class_name CardEffectVisual
extends Resource

## The visual effect scene for one card effect: effect box `effect_index` of
## card `card_id`.

@export var card_id: StringName
@export var effect_index: int
## A Node3D scene whose root implements PlayedVisualEffect.
@export var scene: PackedScene
