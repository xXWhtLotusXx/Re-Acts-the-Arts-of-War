class_name InkAwakeningWorld
extends AwakeningWorld

## The Calligrapher's world: a violet night with drifting ink-wash mountains
## and a great pale paper moon, on which she paints a giant ensō herself, one
## stroke by a travelling brush head that runs dry at the end, flinging ink
## drops; the ink keeps bleeding and dripping while the banner holds.

## Where the ensō is centred, as a share of the screen.
const ENSO_CENTRE: Vector2 = Vector2(0.36, 0.48)
## Its radius, as a share of the screen's height.
const ENSO_RADIUS: float = 0.3
## Where the brush starts, in degrees (screen angles: 0 right, 90 down), and
## how far round it travels.
const ENSO_START_DEGREES: float = 120.0
const ENSO_SWEEP_DEGREES: float = 325.0
const ENSO_POINTS: int = 90
const FLUNG_DROPS: int = 22

var _brush: CanvasBrush = CanvasBrush.new()


func draw_backdrop(canvas: CanvasItem, screen: Vector2, seconds: float, palette: EffectPalette) -> void:
	# Plain-English implementation:
	# 1. Fill the screen with the deep ink colour lifted towards violet, then
	#    a darker band at the foot.
	# 2. Draw three ranges of ink-wash mountains, each drifting sideways at
	#    its own slow speed, paler further back.
	# 3. Draw the paper moon behind the ensō, with a faint violet halo.
	# 4. Draw a few vertical calligraphy columns of faint dashes, drifting up.
	var night: Color = palette.deep.lerp(palette.body, 0.18)
	canvas.draw_rect(Rect2(Vector2.ZERO, screen), night)
	canvas.draw_rect(Rect2(0.0, screen.y * 0.78, screen.x, screen.y * 0.22), palette.deep)
	for range_index: int in range(3):
		var depth: float = float(range_index) / 2.0
		var drift: float = seconds * (12.0 + 10.0 * range_index)
		var baseline: float = screen.y * (0.62 + 0.1 * range_index)
		var outline: PackedVector2Array = PackedVector2Array([Vector2(0.0, screen.y)])
		const STEPS: int = 24
		for step: int in range(STEPS + 1):
			var x: float = screen.x * step / STEPS
			var ridge: float = sin((x + drift) * 0.004 + range_index * 1.7) * 0.6 + sin((x + drift) * 0.011 + range_index) * 0.4
			outline.append(Vector2(x, baseline - ridge * screen.y * (0.09 - 0.02 * range_index)))
		outline.append(Vector2(screen.x, screen.y))
		canvas.draw_colored_polygon(outline, palette.deep.lerp(night, 0.55 - 0.25 * depth))
	var moon_centre: Vector2 = screen * ENSO_CENTRE
	var moon_radius: float = screen.y * (ENSO_RADIUS + 0.09)
	_brush.glow(canvas, moon_centre, moon_radius * 1.35, Color(palette.body, 0.5))
	canvas.draw_circle(moon_centre, moon_radius, palette.light)
	canvas.draw_circle(moon_centre, moon_radius * 0.97, palette.light.lerp(EffectPalette.IVORY, 0.5))
	for column: int in range(4):
		var x: float = screen.x * (0.08 + 0.05 * column) if column < 2 else screen.x * (0.86 + 0.05 * (column - 2))
		for dash: int in range(9):
			var y: float = fposmod(screen.y * (0.1 + 0.11 * dash) - seconds * 18.0, screen.y)
			var length: float = screen.y * (0.02 + 0.025 * _brush.noise(column, dash))
			canvas.draw_line(Vector2(x, y), Vector2(x + 4.0, y + length), Color(palette.light, 0.08), 6.0)


func draw_signature(canvas: CanvasItem, screen: Vector2, seconds: float, formed: float, palette: EffectPalette) -> void:
	# Plain-English implementation:
	# 1. The brush head has travelled `formed` of the way round (eased: it
	#    starts fast and slows into the dry end).
	# 2. Paint the stroke from the start to the head: thick and wet at the
	#    start, thinning, and in its last third split into dry streaks with
	#    gaps between them; a violet edge under the ink.
	# 3. Where the brush first landed, a heavier round press with a little
	#    ink pooling; while the brush travels, its head is a round, blunt
	#    bristle tip, splaying slightly, at the head.
	# 4. Ink drops flung from the stroke fly outward and fall; once formed,
	#    a few drips run down from the stroke's lowest part and the wet start
	#    keeps bleeding outward.
	var centre: Vector2 = screen * ENSO_CENTRE
	var radius: float = screen.y * ENSO_RADIUS
	var head: float = _eased(formed)
	if head <= 0.0:
		return
	var points: PackedVector2Array = PackedVector2Array()
	var widths: PackedFloat32Array = PackedFloat32Array()
	var thickest: float = screen.y * 0.075
	var count: int = maxi(int(ENSO_POINTS * head), 2)
	for index: int in range(count + 1):
		var along: float = head * index / count
		points.append(_enso_point(centre, radius, along))
		widths.append(thickest * _enso_width(along))
	_brush.stroke(canvas, points, _brush.scaled_widths(widths, 1.18), palette.body, 0.12, seconds)
	_brush.stroke(canvas, points, widths, palette.deep, 0.1, seconds)
	_dry_streaks(canvas, centre, radius, head, thickest, palette, seconds)
	var press: Vector2 = _enso_point(centre, radius, 0.0)
	canvas.draw_circle(press, thickest * 0.68, palette.body)
	canvas.draw_circle(press, thickest * 0.62, palette.deep)
	canvas.draw_circle(press + Vector2(thickest * 0.55, thickest * 0.4), thickest * 0.16, palette.deep)
	var bleed: float = clampf(seconds - 1.2, 0.0, 3.5)
	if bleed > 0.0:
		var wet_start: Vector2 = _enso_point(centre, radius, 0.02)
		canvas.draw_circle(wet_start, thickest * (0.55 + 0.06 * bleed), Color(palette.deep, 0.45))
	for drop: int in range(FLUNG_DROPS):
		var flung_at: float = 0.1 + 0.85 * float(drop) / FLUNG_DROPS
		if head < flung_at:
			continue
		var age: float = (head - flung_at) * 0.9 + maxf(seconds - 1.2, 0.0)
		var origin: Vector2 = _enso_point(centre, radius, flung_at)
		var outward: Vector2 = (origin - centre).normalized()
		var speed: float = screen.y * (0.18 + 0.2 * _brush.noise(drop, 3.0))
		var position: Vector2 = origin + outward * speed * age + Vector2.DOWN * screen.y * 0.25 * age * age
		if position.y > screen.y * 1.1:
			continue
		var size: float = screen.y * (0.012 + 0.014 * _brush.noise(drop, 9.0))
		_brush.teardrop(canvas, position, -(outward * speed + Vector2.DOWN * screen.y * 0.5 * age), size * 2.2, palette.deep)
	if formed >= 1.0:
		for drip: int in range(3):
			var drip_origin: Vector2 = _enso_point(centre, radius, 0.35 + 0.08 * drip)
			var drip_length: float = screen.y * 0.06 * clampf(seconds - 1.3 - 0.3 * drip, 0.0, 3.0)
			if drip_length > 0.0:
				canvas.draw_line(drip_origin, drip_origin + Vector2.DOWN * drip_length, palette.deep, screen.y * 0.008)
				canvas.draw_circle(drip_origin + Vector2.DOWN * drip_length, screen.y * 0.009, palette.deep)
	if head < 1.0:
		var head_point: Vector2 = _enso_point(centre, radius, head)
		var heading: Vector2 = (_enso_point(centre, radius, minf(head + 0.01, 1.0)) - _enso_point(centre, radius, maxf(head - 0.01, 0.0))).normalized()
		var head_width: float = thickest * _enso_width(head)
		var across: Vector2 = Vector2(-heading.y, heading.x)
		canvas.draw_circle(head_point, head_width * 0.6, palette.body)
		canvas.draw_circle(head_point, head_width * 0.55, palette.deep)
		for bristle: int in range(3):
			var splay: float = (bristle - 1.0) * head_width * 0.3
			canvas.draw_circle(head_point + across * splay + heading * head_width * 0.18, head_width * 0.2, palette.deep)


func draw_signature_light(canvas: CanvasItem, screen: Vector2, seconds: float, formed: float, palette: EffectPalette) -> void:
	# Plain-English implementation:
	# 1. Once formed, a soft violet light breathes around the ensō, and an
	#    ivory glint runs round it once a second and a half.
	if formed < 1.0:
		return
	var centre: Vector2 = screen * ENSO_CENTRE
	var radius: float = screen.y * ENSO_RADIUS
	var breathing: float = 0.5 + 0.5 * sin(seconds * 3.0)
	_brush.glow(canvas, centre, radius * 1.5, Color(palette.body, 0.06 + 0.05 * breathing))
	var glint: float = fposmod((seconds - 1.2) / 1.5, 1.0)
	_brush.glow(canvas, _enso_point(centre, radius, glint), screen.y * 0.05, Color(EffectPalette.IVORY, 0.9))


func draw_landing(canvas: CanvasItem, feet: Vector2, since_landing: float, palette: EffectPalette) -> void:
	# Plain-English implementation:
	# 1. For half a second after landing: an ink splash spreads flat under
	#    the feet and its drops fly out sideways and fall.
	if since_landing < 0.0 or since_landing > 0.5:
		return
	var spread: float = ease(since_landing / 0.5, 0.4)
	var fade: float = 1.0 - since_landing / 0.5
	canvas.draw_set_transform(feet, 0.0, Vector2(1.0, 0.25))
	canvas.draw_circle(Vector2.ZERO, 260.0 * spread, Color(palette.deep, 0.85 * fade))
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for drop: int in range(10):
		var side: float = -1.0 if drop % 2 == 0 else 1.0
		var speed: float = 500.0 + 400.0 * _brush.noise(drop, 1.0)
		var position: Vector2 = feet + Vector2(side * speed * since_landing, -700.0 * since_landing + 1800.0 * since_landing * since_landing)
		_brush.teardrop(canvas, position, Vector2(side, -1.0 + 3.6 * since_landing), 26.0, Color(palette.deep, fade))


func draw_emblem(canvas: CanvasItem, centre: Vector2, size: float, palette: EffectPalette) -> void:
	# Plain-English implementation:
	# 1. A vermilion seal stamp: a rounded square with a paper rim, carved
	#    with a frame and a few bold strokes in paper colour.
	var half: float = size * 0.5
	var box: Rect2 = Rect2(centre - Vector2(half, half), Vector2(size, size))
	canvas.draw_rect(box.grow(size * 0.05), palette.light)
	canvas.draw_rect(box, palette.signature)
	canvas.draw_rect(box.grow(-size * 0.1), palette.light, false, size * 0.05)
	var stroke_width: float = size * 0.08
	canvas.draw_line(centre + Vector2(-size * 0.26, -size * 0.16), centre + Vector2(size * 0.26, -size * 0.16), palette.light, stroke_width)
	canvas.draw_line(centre + Vector2(0.0, -size * 0.3), centre + Vector2(0.0, size * 0.3), palette.light, stroke_width)
	canvas.draw_line(centre + Vector2(-size * 0.24, size * 0.04), centre + Vector2(-size * 0.1, size * 0.27), palette.light, stroke_width)
	canvas.draw_line(centre + Vector2(size * 0.24, size * 0.04), centre + Vector2(size * 0.1, size * 0.27), palette.light, stroke_width)


func _eased(formed: float) -> float:
	# Plain-English implementation:
	# 1. Ease out: the brush sets off fast and slows into the dry end.
	return 1.0 - pow(1.0 - clampf(formed, 0.0, 1.0), 2.2)


func _enso_point(centre: Vector2, radius: float, along: float) -> Vector2:
	# Plain-English implementation:
	# 1. The point `along` (0 to 1) of the way round the ensō, its radius
	#    swelling slightly as the brush goes round, as a hand-painted circle's
	#    does.
	var angle: float = deg_to_rad(ENSO_START_DEGREES + ENSO_SWEEP_DEGREES * along)
	var wobble: float = radius * (1.0 + 0.04 * sin(along * TAU * 1.5) + 0.05 * along)
	return centre + Vector2(cos(angle), sin(angle)) * wobble


func _enso_width(along: float) -> float:
	# Plain-English implementation:
	# 1. Pressed hard at the start, a full body, then lifting a little at
	#    the end, which stays blunt (the dry streaks feather it).
	if along < 0.06:
		return lerpf(0.9, 1.15, along / 0.06)
	return lerpf(1.15, 0.75, smoothstep(0.06, 1.0, along))


func _dry_streaks(canvas: CanvasItem, centre: Vector2, radius: float, head: float, thickest: float, palette: EffectPalette, seconds: float) -> void:
	# Plain-English implementation:
	# 1. Over the stroke's last third, paper shows through between the
	#    bristles: draw thin paper-coloured lines along it, each starting
	#    where the brush began to run dry and widening as the ink runs out,
	#    so the end feathers into parallel streaks.
	if head < 0.62:
		return
	for streak: int in range(6):
		var across: float = (streak - 2.5) / 2.5 * 0.36
		var starts: float = 0.62 + 0.06 * _brush.noise(streak, 4.0)
		var points: PackedVector2Array = PackedVector2Array()
		var widths: PackedFloat32Array = PackedFloat32Array()
		const STEPS: int = 20
		for step: int in range(STEPS + 1):
			var along: float = lerpf(starts, head, float(step) / STEPS)
			var on_path: Vector2 = _enso_point(centre, radius, along)
			var outward: Vector2 = (on_path - centre).normalized()
			points.append(on_path + outward * across * thickest * _enso_width(along))
			widths.append(thickest * 0.11 * smoothstep(starts, 1.0, along))
		_brush.stroke(canvas, points, widths, palette.light, 0.3, seconds)

