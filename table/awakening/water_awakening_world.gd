class_name WaterAwakeningWorld
extends AwakeningWorld

## The Dancer's world: deep glowing water with drifting light bands and rising
## bubbles, where a whirlpool rises and keeps turning, drawn like a moving
## woodblock-print wave (crisp dark outlines, layered light and dark bands,
## white foam crests curling into claws), with three koi circling it, their
## bodies bending as they swim.

const WHIRLPOOL_CENTRE: Vector2 = Vector2(0.36, 0.5)
## The whirlpool's radius, as a share of the screen's height.
const WHIRLPOOL_RADIUS: float = 0.36
const ARM_COUNT: int = 7
const ARM_POINTS: int = 40
## The whirlpool turns this many times a second once risen.
const TURNS_PER_SECOND: float = 0.22
const KOI_COUNT: int = 3
const KOI_POINTS: int = 18
const BUBBLES: int = 26

var _brush: CanvasBrush = CanvasBrush.new()


func draw_backdrop(canvas: CanvasItem, screen: Vector2, seconds: float, palette: EffectPalette) -> void:
	# Plain-English implementation:
	# 1. Fill the screen with deep water, darker towards the foot, in bands.
	# 2. Draw slow wavering light bands slanting down from the surface.
	# 3. Draw bubbles rising and swaying, each on its own loop.
	var bands: int = 8
	for band: int in range(bands):
		var share: float = float(band) / bands
		canvas.draw_rect(Rect2(0.0, screen.y * share, screen.x, screen.y / bands + 1.0), palette.deep.lerp(Color(0.01, 0.05, 0.08), share * 0.8))
	for ray: int in range(6):
		var top_x: float = screen.x * (0.1 + 0.17 * ray) + sin(seconds * 0.7 + ray) * 40.0
		var outline: PackedVector2Array = PackedVector2Array([
			Vector2(top_x, 0.0), Vector2(top_x + 90.0, 0.0),
			Vector2(top_x + 260.0 + sin(seconds + ray) * 30.0, screen.y), Vector2(top_x + 140.0, screen.y)])
		canvas.draw_colored_polygon(outline, Color(palette.body, 0.05))
	for bubble: int in range(BUBBLES):
		var loop_seconds: float = 3.0 + 2.0 * _brush.noise(bubble, 2.0)
		var rise: float = fposmod(seconds / loop_seconds + _brush.noise(bubble, 5.0), 1.0)
		var x: float = screen.x * _brush.noise(bubble, 8.0) + sin(seconds * 2.0 + bubble) * 12.0
		var y: float = screen.y * (1.05 - rise * 1.15)
		var radius: float = 4.0 + 9.0 * _brush.noise(bubble, 11.0)
		canvas.draw_arc(Vector2(x, y), radius, 0.0, TAU, 16, Color(palette.light, 0.35), 2.0)


func draw_signature(canvas: CanvasItem, screen: Vector2, seconds: float, formed: float, palette: EffectPalette) -> void:
	# Plain-English implementation:
	# 1. The whirlpool rises: its arms grow out from the middle as it forms,
	#    turning faster while it does, and keep turning after.
	# 2. Draw a dark eye in the middle, then each spiral arm as a tapering
	#    wave: a crisp dark outline, the body colour, a lighter inner band,
	#    and along its outer edge a white foam crest breaking into claws that
	#    curl back against the turn.
	# 3. Draw the three koi circling it, coming in as it forms.
	var centre: Vector2 = screen * WHIRLPOOL_CENTRE
	var radius: float = screen.y * WHIRLPOOL_RADIUS
	var risen: float = smoothstep(0.0, 1.0, formed)
	if risen <= 0.0:
		return
	var turn: float = _turn(seconds)
	canvas.draw_circle(centre, radius * 0.16 * risen, Color(0.0, 0.02, 0.04, 0.9))
	for arm: int in range(ARM_COUNT):
		var points: PackedVector2Array = PackedVector2Array()
		var widths: PackedFloat32Array = PackedFloat32Array()
		for index: int in range(ARM_POINTS + 1):
			var along: float = float(index) / ARM_POINTS * risen
			points.append(_spiral_point(centre, radius, arm, along, turn))
			widths.append(screen.y * 0.05 * sin(PI * clampf(along, 0.0, 1.0)) * (0.4 + 0.6 * along))
		_brush.stroke(canvas, points, _brush.scaled_widths(widths, 1.35), Color(0.01, 0.07, 0.14), 0.04, seconds)
		_brush.stroke(canvas, points, widths, palette.deep.lerp(palette.body, 0.55), 0.04, seconds)
		_brush.stroke(canvas, points, _brush.scaled_widths(widths, 0.5), palette.body.lerp(palette.light, 0.2), 0.08, seconds)
		_draw_foam_crest(canvas, centre, radius, arm, risen, turn, screen.y, palette, seconds)
	for koi: int in range(KOI_COUNT):
		_draw_koi(canvas, centre, radius, koi, seconds, formed, palette)


func _draw_foam_crest(canvas: CanvasItem, centre: Vector2, radius: float, arm: int, risen: float, turn: float, screen_height: float, palette: EffectPalette, seconds: float) -> void:
	# Plain-English implementation:
	# 1. A thin white crest along the arm's outer edge, from a third of the
	#    way out.
	# 2. Every few points along it, a claw: a short white hook curling back
	#    against the turn and ending in a small round tip.
	var crest: PackedVector2Array = PackedVector2Array()
	var widths: PackedFloat32Array = PackedFloat32Array()
	for index: int in range(ARM_POINTS + 1):
		var along: float = (0.3 + 0.7 * float(index) / ARM_POINTS) * risen
		var on_arm: Vector2 = _spiral_point(centre, radius, arm, along, turn)
		var outward: Vector2 = (on_arm - centre).normalized()
		crest.append(on_arm + outward * screen_height * 0.02 * sin(PI * along))
		widths.append(screen_height * 0.009 * sin(PI * clampf(along, 0.0, 1.0)))
	_brush.stroke(canvas, crest, widths, palette.light, 0.15, seconds)
	for claw: int in range(3, ARM_POINTS, 8):
		var base: Vector2 = crest[claw]
		var back: Vector2 = (crest[claw - 2] - crest[claw]).normalized()
		var outward: Vector2 = (base - centre).normalized()
		var size: float = screen_height * 0.03 * sin(PI * float(claw) / ARM_POINTS)
		var hook: PackedVector2Array = PackedVector2Array()
		var hook_widths: PackedFloat32Array = PackedFloat32Array()
		for step: int in range(7):
			var bend: float = float(step) / 6.0
			hook.append(base + outward * size * sin(bend * PI * 0.8) + back * size * (bend * 1.2))
			hook_widths.append(screen_height * 0.008 * (1.0 - bend * 0.6))
		_brush.stroke(canvas, hook, hook_widths, palette.light, 0.1, seconds)
		canvas.draw_circle(hook[6], screen_height * 0.005, palette.light)


func draw_signature_light(canvas: CanvasItem, screen: Vector2, seconds: float, formed: float, palette: EffectPalette) -> void:
	# Plain-English implementation:
	# 1. Each arm carries a glowing crest of foam along its outer edge, and
	#    the whirlpool's middle glows, brighter once formed.
	var centre: Vector2 = screen * WHIRLPOOL_CENTRE
	var radius: float = screen.y * WHIRLPOOL_RADIUS
	var risen: float = smoothstep(0.0, 1.0, formed)
	if risen <= 0.0:
		return
	var turn: float = _turn(seconds)
	_brush.glow(canvas, centre, radius * 0.5 * risen, Color(palette.body, 0.45))
	for arm: int in range(ARM_COUNT):
		var points: PackedVector2Array = PackedVector2Array()
		var widths: PackedFloat32Array = PackedFloat32Array()
		for index: int in range(ARM_POINTS + 1):
			var along: float = float(index) / ARM_POINTS * risen
			points.append(_spiral_point(centre, radius, arm, along + 0.015, turn))
			widths.append(screen.y * 0.012 * sin(PI * clampf(along, 0.0, 1.0)))
		_brush.stroke(canvas, points, widths, Color(palette.light, 0.8), 0.2, seconds)


func draw_landing(canvas: CanvasItem, feet: Vector2, since_landing: float, palette: EffectPalette) -> void:
	# Plain-English implementation:
	# 1. For half a second after landing: rings spread out flat from the
	#    feet, and a crown of drops leaps up and falls.
	if since_landing < 0.0 or since_landing > 0.5:
		return
	var fade: float = 1.0 - since_landing / 0.5
	canvas.draw_set_transform(feet, 0.0, Vector2(1.0, 0.25))
	for ring: int in range(3):
		var spread: float = ease(clampf(since_landing / 0.5 - 0.12 * ring, 0.0, 1.0), 0.4)
		canvas.draw_arc(Vector2.ZERO, 300.0 * spread + 20.0, 0.0, TAU, 48, Color(palette.light, fade), 10.0)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for drop: int in range(12):
		var angle: float = PI + PI * (drop + 0.5) / 12.0
		var speed: float = 600.0 + 300.0 * _brush.noise(drop, 6.0)
		var position: Vector2 = feet + Vector2(cos(angle) * speed * 0.5, sin(angle) * speed) * since_landing + Vector2.DOWN * 2400.0 * since_landing * since_landing
		_brush.teardrop(canvas, position, Vector2(cos(angle) * 0.5, sin(angle) + 4.8 * since_landing), 24.0, Color(palette.body.lerp(palette.light, 0.4), fade))


func draw_emblem(canvas: CanvasItem, centre: Vector2, size: float, palette: EffectPalette) -> void:
	# Plain-English implementation:
	# 1. A water drop: a foam-rimmed teardrop pointing up, cyan inside, with
	#    a white highlight.
	_brush.teardrop(canvas, centre + Vector2(0.0, size * 0.08), Vector2.UP, size * 1.25, palette.light)
	_brush.teardrop(canvas, centre + Vector2(0.0, size * 0.08), Vector2.UP, size * 1.05, palette.body)
	canvas.draw_circle(centre + Vector2(-size * 0.1, size * 0.08), size * 0.08, palette.light)


func _turn(seconds: float) -> float:
	# Plain-English implementation:
	# 1. How far the whirlpool has turned, in radians: quickly while rising
	#    (until 1.2 s), then steadily.
	var rising: float = minf(seconds, 1.2)
	return TAU * (rising * TURNS_PER_SECOND * 2.0 + maxf(seconds - 1.2, 0.0) * TURNS_PER_SECOND)


func _spiral_point(centre: Vector2, radius: float, arm: int, along: float, turn: float) -> Vector2:
	# Plain-English implementation:
	# 1. Arms spiral out from the middle: the angle winds on as the radius
	#    grows, each arm starting at its own angle; flattened a little so the
	#    whirlpool reads as seen from slightly above.
	var angle: float = TAU * arm / ARM_COUNT + along * 3.4 - turn
	var reach: float = radius * (0.12 + 0.88 * along)
	return centre + Vector2(cos(angle), sin(angle) * 0.62) * reach


func _draw_koi(canvas: CanvasItem, centre: Vector2, radius: float, koi: int, seconds: float, formed: float, palette: EffectPalette) -> void:
	# Plain-English implementation:
	# 1. Each koi circles the whirlpool at its own distance, swimming in from
	#    outside as it forms, darting and gliding (its pace swells and eases).
	# 2. Its spine follows its orbit behind its head; a wave travels down it,
	#    growing towards the tail.
	# 3. Behind it: a faint water trail and a few bubbles.
	# 4. Its long forked tail fin: two see-through lobes trailing from the
	#    tail, lagging and fluttering, with glowing beads along them.
	# 5. Its two long pectoral fins near the head, swept back, fluttering.
	# 6. Its body: a pale rim, its own colour, a darker back down the middle,
	#    a few markings, and two eyes near its rounded head.
	var colours: Array[Color] = [palette.colour(EffectPalette.Role.FIRST_ACCENT), palette.colour(EffectPalette.Role.SECOND_ACCENT), palette.signature]
	var colour: Color = colours[koi % colours.size()]
	var orbit: float = radius * (0.72 + 0.16 * koi) * (1.0 + 0.6 * (1.0 - smoothstep(0.0, 1.0, formed)))
	var pace: float = 0.9 + 0.15 * koi
	var head_angle: float = TAU * koi / KOI_COUNT + seconds * pace + 0.25 * sin(seconds * 2.4 + koi)
	var body_length: float = radius * 0.5
	var spine: PackedVector2Array = PackedVector2Array()
	var widths: PackedFloat32Array = PackedFloat32Array()
	for index: int in range(KOI_POINTS + 1):
		var behind: float = float(index) / KOI_POINTS
		var angle: float = head_angle - behind * body_length / orbit
		var on_orbit: Vector2 = centre + Vector2(cos(angle), sin(angle) * 0.62) * orbit
		var bend: float = sin(seconds * 8.0 - behind * 5.0 + koi) * radius * 0.045 * pow(behind, 1.5)
		var outward: Vector2 = (on_orbit - centre).normalized()
		spine.append(on_orbit + outward * bend)
		widths.append(radius * 0.11 * _koi_width(behind))
	var tail: Vector2 = spine[KOI_POINTS]
	var tail_direction: Vector2 = (spine[KOI_POINTS] - spine[KOI_POINTS - 3]).normalized()
	var tail_side: Vector2 = Vector2(-tail_direction.y, tail_direction.x)
	for bubble: int in range(4):
		var age: float = fposmod(seconds * 1.3 + bubble * 0.25, 1.0)
		var trail_angle: float = head_angle - (body_length * 1.4 + radius * 0.3 * age) / orbit
		var at: Vector2 = centre + Vector2(cos(trail_angle), sin(trail_angle) * 0.62) * orbit + Vector2(0.0, -radius * 0.12 * age)
		canvas.draw_arc(at, radius * (0.012 + 0.01 * (bubble % 2)), 0.0, TAU, 12, Color(palette.light, 0.7 * (1.0 - age)), 2.0)
	var trail: PackedVector2Array = PackedVector2Array()
	var trail_widths: PackedFloat32Array = PackedFloat32Array()
	for index: int in range(12):
		var trail_angle: float = head_angle - (body_length * (1.0 + 0.1 * index)) / orbit
		trail.append(centre + Vector2(cos(trail_angle), sin(trail_angle) * 0.62) * orbit)
		trail_widths.append(radius * 0.05 * (1.0 - index / 12.0))
	_brush.stroke(canvas, trail, trail_widths, Color(palette.light, 0.25), 0.2, seconds)
	for lobe: float in [-1.0, 1.0]:
		var lobe_points: PackedVector2Array = PackedVector2Array()
		var lobe_widths: PackedFloat32Array = PackedFloat32Array()
		for step: int in range(10):
			var along: float = float(step) / 9.0
			var lag: float = sin(seconds * 8.0 - 5.0 - along * 3.0 + koi + lobe) * radius * 0.05 * along
			lobe_points.append(tail + tail_direction * radius * 0.2 * along + tail_side * (lobe * radius * 0.09 * along + lag))
			lobe_widths.append(radius * 0.07 * sin(PI * clampf(0.15 + along * 0.85, 0.0, 1.0)))
		_brush.stroke(canvas, lobe_points, lobe_widths, Color(colour.lerp(palette.light, 0.35), 0.55), 0.12, seconds)
		for bead: int in range(2, 9, 2):
			canvas.draw_circle(lobe_points[bead], radius * 0.008, Color(palette.body.lerp(palette.light, 0.3), 0.95))
	var head_direction: Vector2 = (spine[0] - spine[2]).normalized()
	var head_side: Vector2 = Vector2(-head_direction.y, head_direction.x)
	for side: float in [-1.0, 1.0]:
		var root: Vector2 = spine[4] + head_side * side * widths[4] * 0.35
		var flutter: float = 0.3 * sin(seconds * 9.0 + side * 1.4 + koi)
		var sweep: Vector2 = (head_side * side * (0.9 + flutter) - head_direction * 0.8).normalized()
		var fin: PackedVector2Array = PackedVector2Array()
		var fin_widths: PackedFloat32Array = PackedFloat32Array()
		for step: int in range(7):
			var along: float = float(step) / 6.0
			fin.append(root + sweep * radius * 0.13 * along - head_direction * radius * 0.03 * along * along)
			fin_widths.append(radius * 0.05 * sin(PI * clampf(0.2 + along * 0.8, 0.0, 1.0)))
		_brush.stroke(canvas, fin, fin_widths, Color(colour.lerp(palette.light, 0.45), 0.6), 0.1, seconds)
	_brush.stroke(canvas, spine, _brush.scaled_widths(widths, 1.22), palette.light, 0.03, seconds)
	_brush.stroke(canvas, spine, widths, colour, 0.03, seconds)
	_brush.stroke(canvas, spine, _brush.scaled_widths(widths, 0.4), colour.darkened(0.25), 0.05, seconds)
	for marking: int in range(3):
		var at: int = 3 + marking * 4 + koi % 2
		canvas.draw_circle(spine[at] + head_side * widths[at] * (0.15 - 0.2 * (marking % 2)), widths[at] * 0.28, palette.light if marking != 1 else palette.signature)
	for side: float in [-1.0, 1.0]:
		canvas.draw_circle(spine[1] + head_side * side * widths[1] * 0.3, radius * 0.01, Color(0.02, 0.02, 0.05))


func _koi_width(behind: float) -> float:
	# Plain-English implementation:
	# 1. Round at the head, widest a quarter of the way back, narrowing to a
	#    thin root at the tail.
	if behind < 0.25:
		return lerpf(0.65, 1.0, smoothstep(0.0, 0.25, behind))
	return lerpf(1.0, 0.15, smoothstep(0.25, 1.0, behind))

