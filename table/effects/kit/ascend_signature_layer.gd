class_name AscendSignatureLayer
extends EffectLayer

## The Ascending Artist's own awakening signature, laid on the board around
## their standee inside the shared Ascend effect: whatever scene their palette
## names (the Calligrapher's gold ensō, the Dancer's spiralling water ring and
## koi). The shared effect decides when; the Artist decides what.

var _signature: EffectLayer


func begin(palette: EffectPalette, variation_seed: int) -> void:
	# Plain-English implementation:
	# 1. Report an error and draw nothing when the palette names no
	#    signature, or its root isn't an EffectLayer.
	# 2. Otherwise instance it under the layer and begin it.
	var instance: Node = null if palette.ascend_signature == null else palette.ascend_signature.instantiate()
	_signature = instance as EffectLayer
	if _signature == null:
		push_error("The palette has no Ascend signature to lay on the board.")
		if instance != null:
			instance.free()
		return
	add_child(_signature)
	_signature.begin(palette, variation_seed)


func show_at(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Show the signature at the time, if there is one.
	if _signature != null:
		_signature.show_at(elapsed_milliseconds)


func end_milliseconds() -> int:
	# Plain-English implementation:
	# 1. The signature's end, or 0 without one.
	return 0 if _signature == null else _signature.end_milliseconds()
