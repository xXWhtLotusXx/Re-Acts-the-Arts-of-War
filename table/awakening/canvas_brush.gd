class_name CanvasBrush
extends RefCounted

## Draws the hand-made shapes of the awakening worlds on a canvas: tapered
## strokes with ragged edges that change on twos, soft glows, teardrops.

## Ragged edges change this many times a second, as the table's effects do.
const BOIL_FRAMES_PER_SECOND: float = 12.0


## The hand-drawn frame for that time.
func boil_frame(seconds: float) -> int:
	# Plain-English implementation:
	# 1. Whole twelfths of a second.
	return int(floor(seconds * BOIL_FRAMES_PER_SECOND))


## A repeatable pseudo-random value from 0 to 1 for two numbers.
func noise(first: float, second: float) -> float:
	# Plain-English implementation:
	# 1. The fractional part of a large sine of a dot product (the classic
	#    shader hash), so the same numbers always give the same value.
	return fposmod(sin(first * 127.1 + second * 311.7) * 43758.5453, 1.0)


## A filled stroke along `points`, `widths` wide at each, its edges roughened
## by `raggedness` (a share of the width) on the frame for `seconds`.
func stroke(canvas: CanvasItem, points: PackedVector2Array, widths: PackedFloat32Array, colour: Color, raggedness: float, seconds: float) -> void:
	# Plain-English implementation:
	# 1. Need at least two points.
	# 2. At each point, the sideways direction across the path; offset each
	#    side by half the width, roughened by a repeatable noise for this
	#    hand-drawn frame.
	# 3. Fill the strip between the two sides as explicit triangles, so a
	#    tight curve never fails to triangulate.
	if points.size() < 2:
		return
	var frame: int = boil_frame(seconds)
	var vertices: PackedVector2Array = PackedVector2Array()
	var indices: PackedInt32Array = PackedInt32Array()
	for index: int in range(points.size()):
		var before: Vector2 = points[maxi(index - 1, 0)]
		var after: Vector2 = points[mini(index + 1, points.size() - 1)]
		var direction: Vector2 = (after - before).normalized()
		var side: Vector2 = Vector2(-direction.y, direction.x)
		var half_width: float = widths[index] * 0.5
		var left_rough: float = 1.0 + raggedness * (noise(index, frame) - 0.5) * 2.0
		var right_rough: float = 1.0 + raggedness * (noise(index + 0.5, frame + 7.0) - 0.5) * 2.0
		vertices.append(points[index] + side * half_width * left_rough)
		vertices.append(points[index] - side * half_width * right_rough)
		if index > 0:
			var first: int = (index - 1) * 2
			indices.append_array(PackedInt32Array([first, first + 1, first + 2, first + 1, first + 3, first + 2]))
	var colours: PackedColorArray = PackedColorArray()
	colours.resize(vertices.size())
	colours.fill(colour)
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices, vertices, colours)


## A copy of the widths, each multiplied by the factor.
func scaled_widths(widths: PackedFloat32Array, factor: float) -> PackedFloat32Array:
	# Plain-English implementation:
	# 1. Multiply each width by the factor into a new array.
	var scaled: PackedFloat32Array = PackedFloat32Array()
	for width: float in widths:
		scaled.append(width * factor)
	return scaled


## A soft round glow: rings fading out from a bright middle.
func glow(canvas: CanvasItem, centre: Vector2, radius: float, colour: Color) -> void:
	# Plain-English implementation:
	# 1. Draw RINGS filled circles from the outside in, each a little more
	#    opaque, so the middle is brightest.
	const RINGS: int = 8
	for ring: int in range(RINGS, 0, -1):
		var share: float = float(ring) / RINGS
		canvas.draw_circle(centre, radius * share, Color(colour, colour.a * (1.0 - share) * 0.35 + 0.02))


## A liquid drop moving along `direction`, `size` long: a round body in
## front and a soft, rounded tail trailing behind, never a point.
func teardrop(canvas: CanvasItem, centre: Vector2, direction: Vector2, size: float, colour: Color) -> void:
	# Plain-English implementation:
	# 1. A round body ahead of the centre and a small round tail behind it.
	# 2. Join them with the band between their sides, so the outline runs
	#    smoothly from the body to the tail.
	var forward: Vector2 = direction.normalized() if direction.length() > 0.001 else Vector2.UP
	var side: Vector2 = Vector2(-forward.y, forward.x)
	var body_centre: Vector2 = centre + forward * size * 0.12
	var body_radius: float = size * 0.3
	var tail_centre: Vector2 = centre - forward * size * 0.26
	var tail_radius: float = size * 0.17
	canvas.draw_circle(body_centre, body_radius, colour)
	canvas.draw_circle(tail_centre, tail_radius, colour)
	canvas.draw_colored_polygon(PackedVector2Array([
		body_centre + side * body_radius, tail_centre + side * tail_radius,
		tail_centre - side * tail_radius, body_centre - side * body_radius]), colour)
