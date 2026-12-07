class_name LayeredVisualEffect
extends PlayedVisualEffect

## The root of every visual effect scene: a stack of layers (light flash,
## core, body, thrown-off pieces, a mark on the table) played on the effect's
## own clock. advance() only moves the clock on; each layer then shows itself
## as it is at that time.

var _layers: Array[EffectLayer] = []
var _elapsed_milliseconds: int = 0
var _length_milliseconds: int = 0


func start(palette: EffectPalette, variation_seed: int) -> int:
	# Plain-English implementation:
	# 1. Gather the layers, begin each in the palette with the play's
	#    variation seed, and work out the
	#    effect's length: the latest layer end.
	# 2. Show the first moment and return the length.
	_layers = LayerGathering.new().layers_under(self)
	_length_milliseconds = 0
	for layer: EffectLayer in _layers:
		layer.begin(palette, variation_seed)
		_length_milliseconds = maxi(_length_milliseconds, layer.end_milliseconds())
	_elapsed_milliseconds = 0
	_show()
	return _length_milliseconds


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Move the clock on and show every layer at the new time.
	_elapsed_milliseconds += elapsed_milliseconds
	_show()


## The milliseconds since the effect started, for tests.
func elapsed_milliseconds() -> int:
	# Plain-English implementation:
	# 1. Return the effect's clock.
	return _elapsed_milliseconds


## The layers the effect drives, for tests.
func layers() -> Array[EffectLayer]:
	# Plain-English implementation:
	# 1. Return a copy of the gathered layers.
	return _layers.duplicate()


func _show() -> void:
	# Plain-English implementation:
	# 1. Show each layer at the effect's time.
	for layer: EffectLayer in _layers:
		layer.show_at(_elapsed_milliseconds)
