class_name LayerGathering
extends RefCounted

## Finds the layers an effect or a group drives: the EffectLayers below a
## node, not looking inside a layer (a group drives its own).


func layers_under(root: Node) -> Array[EffectLayer]:
	# Plain-English implementation:
	# 1. Walk the children in order; keep each EffectLayer, and look inside
	#    any other node for more.
	var found: Array[EffectLayer] = []
	for child: Node in root.get_children():
		var layer: EffectLayer = child as EffectLayer
		if layer != null:
			found.append(layer)
		else:
			found.append_array(layers_under(child))
	return found
