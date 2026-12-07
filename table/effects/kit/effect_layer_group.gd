class_name EffectLayerGroup
extends EffectLayer

## A group of layers played together, shifted in time: the root of every
## shared recipe (an impact, a seal stamp, an ink splat, water rings), so one
## effect can drop in a recipe and start it when it needs to.

## The group's layers start this long after the effect does.
@export var delay_milliseconds: int = 0

var _layers: Array[EffectLayer] = []


func begin(palette: EffectPalette, variation_seed: int) -> void:
	# Plain-English implementation:
	# 1. Gather the layers under the group and begin each with the seed.
	_layers = LayerGathering.new().layers_under(self)
	for layer: EffectLayer in _layers:
		layer.begin(palette, variation_seed)


func show_at(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Show every layer at the time less the delay.
	for layer: EffectLayer in _layers:
		layer.show_at(elapsed_milliseconds - delay_milliseconds)


func end_milliseconds() -> int:
	# Plain-English implementation:
	# 1. The delay plus the latest end among the layers.
	var latest: int = 0
	for layer: EffectLayer in _layers:
		latest = maxi(latest, layer.end_milliseconds())
	return delay_milliseconds + latest
