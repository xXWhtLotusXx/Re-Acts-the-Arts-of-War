class_name ArtistAwakeningSequence
extends AscensionPresentation

## The Ascension sequence every Artist shares, on one clock (the beat table in
## docs/vfx/artist_vfx_recipe.md, section 4): the wipe into their world, their
## signature forming, the character entering and their eyes igniting, gold
## rushing in as the "ASCENDED" banner slams down, a hold where everything
## keeps moving, and the white-gold flash back to the table. The Artist's own
## world (AwakeningWorld) draws what fills each beat; the timing, the gold and
## the banner are the same for everyone.

const WIPE_END_MILLISECONDS: int = 300
const SIGNATURE_START_MILLISECONDS: int = 300
const SIGNATURE_FORMED_MILLISECONDS: int = 1200
const CHARACTER_START_MILLISECONDS: int = 1200
const CHARACTER_LANDS_MILLISECONDS: int = 2000
const EYES_IGNITE_MILLISECONDS: int = 2200
const GOLD_START_MILLISECONDS: int = 2400
const BANNER_LANDS_MILLISECONDS: int = 2600
const HOLD_START_MILLISECONDS: int = 3600
const FLASH_START_MILLISECONDS: int = 4600
## The flash is full and the world is taken away underneath it.
const FLASH_FULL_MILLISECONDS: int = 4750
const SEQUENCE_END_MILLISECONDS: int = 5000
## Drawn above the table and its announcements.
const LAYER: int = 10
const BANNER_TEXT: String = "ASCENDED"
const BANNER_FONT_SIZE: int = 118
## Two frames at 60 frames a second, as every impact flash.
const IMPACT_FLASH_MILLISECONDS: int = 34
const GOLD_SPARKS: int = 46
const FLASH_COLOUR: Color = Color(1.0, 0.95, 0.78)

var _visuals: ArtistVisuals
var _elapsed_milliseconds: int = 0
var _is_playing: bool = false
var _brush: CanvasBrush = CanvasBrush.new()
## Clips everything inside it to the part of the screen the wipe has covered.
var _wipe: Control
var _backdrop: Control
var _signature: Control
var _character: Control
var _light: Control
var _banner: Control
var _flash: Control


func _ready() -> void:
	# Plain-English implementation:
	# 1. Sit above the table's other layers, hidden.
	# 2. Build the wipe (a full-screen control that only clips its children to
	#    the covered part) holding, in drawing order, the backdrop, the
	#    signature, the character, the additive light and the banner; and the
	#    flash above it all, unclipped.
	# 3. Each control draws its part of the current moment.
	layer = LAYER
	visible = false
	_wipe = _full_screen_control(self)
	_wipe.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	_wipe.draw.connect(_draw_wipe)
	_backdrop = _full_screen_control(_wipe)
	_backdrop.draw.connect(_draw_backdrop)
	_signature = _full_screen_control(_wipe)
	_signature.draw.connect(_draw_signature)
	_character = _full_screen_control(_wipe)
	_character.draw.connect(_draw_character)
	_light = _full_screen_control(_wipe)
	var additive: CanvasItemMaterial = CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_light.material = additive
	_light.draw.connect(_draw_light)
	_banner = _full_screen_control(_wipe)
	_banner.draw.connect(_draw_banner)
	_flash = _full_screen_control(self)
	_flash.draw.connect(_draw_flash)


func play(visuals: ArtistVisuals) -> int:
	# Plain-English implementation:
	# 1. Without visuals or an awakening world, show nothing and return 0.
	# 2. Keep the Artist's visuals, start the clock at 0, show the layer and
	#    draw the first moment. Return SEQUENCE_END_MILLISECONDS.
	if visuals == null or visuals.awakening_world == null:
		return 0
	_visuals = visuals
	_elapsed_milliseconds = 0
	_is_playing = true
	visible = true
	_redraw()
	return SEQUENCE_END_MILLISECONDS


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Do nothing unless playing.
	# 2. Move the clock on; at the end, stop and hide; otherwise redraw.
	if not _is_playing:
		return
	_elapsed_milliseconds += elapsed_milliseconds
	if _elapsed_milliseconds >= SEQUENCE_END_MILLISECONDS:
		_is_playing = false
		visible = false
		return
	_redraw()


func is_playing() -> bool:
	# Plain-English implementation:
	# 1. Return whether the sequence is running.
	return _is_playing


## The milliseconds since the sequence started, for tests.
func elapsed_milliseconds() -> int:
	# Plain-English implementation:
	# 1. Return the clock.
	return _elapsed_milliseconds


## How much of the screen the Artist's world covers now (0 to 1): it grows
## with the wipe, covers everything (so the table can't be seen) until the
## flash is full, then is gone.
func world_coverage() -> float:
	# Plain-English implementation:
	# 1. Nothing when not playing or from FLASH_FULL_MILLISECONDS on.
	# 2. Otherwise the eased wipe progress, 1 from WIPE_END_MILLISECONDS.
	if not _is_playing or _elapsed_milliseconds >= FLASH_FULL_MILLISECONDS:
		return 0.0
	return _wipe_progress()


## How far the signature has formed (0 to 1): from its start, fully formed at
## SIGNATURE_FORMED_MILLISECONDS.
func signature_formed() -> float:
	# Plain-English implementation:
	# 1. The share of the forming beat that has passed, clamped.
	return _beat_share(SIGNATURE_START_MILLISECONDS, SIGNATURE_FORMED_MILLISECONDS)


## How far the character's entry has gone (0 to 1): it lands at
## CHARACTER_LANDS_MILLISECONDS.
func character_entry() -> float:
	# Plain-English implementation:
	# 1. The share of the entry beat that has passed, clamped.
	return _beat_share(CHARACTER_START_MILLISECONDS, CHARACTER_LANDS_MILLISECONDS)


func eyes_lit() -> bool:
	# Plain-English implementation:
	# 1. True from EYES_IGNITE_MILLISECONDS.
	return _elapsed_milliseconds >= EYES_IGNITE_MILLISECONDS


func banner_landed() -> bool:
	# Plain-English implementation:
	# 1. True from BANNER_LANDS_MILLISECONDS.
	return _elapsed_milliseconds >= BANNER_LANDS_MILLISECONDS


## How strong the white-gold flash back to the table is now (0 to 1).
func flash_strength() -> float:
	# Plain-English implementation:
	# 1. Rises from FLASH_START_MILLISECONDS to full at
	#    FLASH_FULL_MILLISECONDS, then falls to nothing at the end.
	var now: int = _elapsed_milliseconds
	if now < FLASH_START_MILLISECONDS:
		return 0.0
	if now < FLASH_FULL_MILLISECONDS:
		return float(now - FLASH_START_MILLISECONDS) / (FLASH_FULL_MILLISECONDS - FLASH_START_MILLISECONDS)
	return clampf(1.0 - float(now - FLASH_FULL_MILLISECONDS) / (SEQUENCE_END_MILLISECONDS - FLASH_FULL_MILLISECONDS), 0.0, 1.0)


func _redraw() -> void:
	# Plain-English implementation:
	# 1. Ask every control to draw the new moment.
	for control: Control in [_wipe, _backdrop, _signature, _character, _light, _banner, _flash]:
		control.queue_redraw()


func _full_screen_control(parent: Node) -> Control:
	# Plain-English implementation:
	# 1. Add a control filling its parent, letting clicks through.
	var control: Control = Control.new()
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(control)
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return control


func _beat_share(from_milliseconds: int, to_milliseconds: int) -> float:
	# Plain-English implementation:
	# 1. How far the clock is from one time to the other, clamped to 0 to 1.
	return clampf(float(_elapsed_milliseconds - from_milliseconds) / (to_milliseconds - from_milliseconds), 0.0, 1.0)


func _wipe_progress() -> float:
	# Plain-English implementation:
	# 1. Ease out over the wipe beat: quick to start, settling at full.
	var share: float = _beat_share(0, WIPE_END_MILLISECONDS)
	return 1.0 - pow(1.0 - share, 3.0)


func _seconds() -> float:
	# Plain-English implementation:
	# 1. The clock in seconds.
	return _elapsed_milliseconds / 1000.0


func _palette() -> EffectPalette:
	# Plain-English implementation:
	# 1. The Artist's palette.
	return _visuals.effect_palette


func _draw_wipe() -> void:
	# Plain-English implementation:
	# 1. Cover the screen from the right with a slanted, ragged edge that
	#    sweeps left as the wipe goes on (a strip of explicit triangles from
	#    the edge to the right side); the whole screen once it has.
	var coverage: float = world_coverage()
	if coverage <= 0.0:
		return
	var screen: Vector2 = _wipe.size
	if coverage >= 1.0:
		_wipe.draw_rect(Rect2(Vector2.ZERO, screen), Color.WHITE)
		return
	var slant: float = screen.y * 0.35
	var edge_x: float = lerpf(screen.x + slant, -slant, coverage)
	var vertices: PackedVector2Array = PackedVector2Array()
	var indices: PackedInt32Array = PackedInt32Array()
	const STEPS: int = 16
	for step: int in range(STEPS + 1):
		var y: float = screen.y * (1.0 - float(step) / STEPS)
		var rough: float = (_brush.noise(step, _brush.boil_frame(_seconds())) - 0.5) * 50.0
		vertices.append(Vector2(minf(edge_x + slant * (0.5 - float(step) / STEPS) + rough, screen.x), y))
		vertices.append(Vector2(screen.x, y))
		if step > 0:
			var first: int = (step - 1) * 2
			indices.append_array(PackedInt32Array([first, first + 1, first + 2, first + 1, first + 3, first + 2]))
	var colours: PackedColorArray = PackedColorArray()
	colours.resize(vertices.size())
	colours.fill(Color.WHITE)
	RenderingServer.canvas_item_add_triangle_array(_wipe.get_canvas_item(), indices, vertices, colours)


func _draw_backdrop() -> void:
	# Plain-English implementation:
	# 1. The Artist's world fills the screen.
	if _visuals == null:
		return
	_visuals.awakening_world.draw_backdrop(_backdrop, _backdrop.size, _seconds(), _palette())


func _draw_signature() -> void:
	# Plain-English implementation:
	# 1. The Artist's signature, as formed as the clock says.
	if _visuals == null:
		return
	_visuals.awakening_world.draw_signature(_signature, _signature.size, _seconds(), signature_formed(), _palette())


func _draw_character() -> void:
	# Plain-English implementation:
	# 1. Nothing before the entry starts or without art.
	# 2. The character sweeps in from the right and settles into place,
	#    overshooting a little as it lands; then it hovers and breathes.
	# 3. Behind it, a gold aura of its own outline; under it, the world's
	#    landing for half a second after it lands.
	if _visuals == null or _visuals.awakening_art == null or _elapsed_milliseconds < CHARACTER_START_MILLISECONDS:
		return
	var art_rectangle: Rect2 = _character_rectangle()
	var entry: float = character_entry()
	var alpha: float = clampf(entry * 2.5, 0.0, 1.0)
	var aura: float = 0.35 + 0.15 * sin(_seconds() * 4.0) if entry >= 1.0 else 0.25 * entry
	var aura_rectangle: Rect2 = art_rectangle.grow(art_rectangle.size.y * 0.012)
	_character.draw_texture_rect(_visuals.awakening_art, aura_rectangle, false, Color(EffectPalette.GOLD, aura * alpha))
	_character.draw_texture_rect(_visuals.awakening_art, art_rectangle, false, Color(1.0, 1.0, 1.0, alpha))
	var since_landing: float = (_elapsed_milliseconds - CHARACTER_LANDS_MILLISECONDS) / 1000.0
	var feet: Vector2 = Vector2(art_rectangle.get_center().x, art_rectangle.end.y - art_rectangle.size.y * 0.04)
	_visuals.awakening_world.draw_landing(_character, feet, since_landing, _palette())


func _character_rectangle() -> Rect2:
	# Plain-English implementation:
	# 1. The art is 92% of the screen's height, keeping its shape, its middle
	#    at two thirds across.
	# 2. Entering: it starts half a screen to the right, a little larger,
	#    and eases in with a small overshoot, landing exactly at its place.
	# 3. Landed: it bobs gently up and down.
	var screen: Vector2 = _character.size
	var texture_size: Vector2 = _visuals.awakening_art.get_size()
	var height: float = screen.y * 0.92
	var size: Vector2 = Vector2(height * texture_size.x / texture_size.y, height)
	var centre: Vector2 = Vector2(screen.x * 0.67, screen.y * 0.53)
	var entry: float = character_entry()
	var settle: float = 1.0 + 2.70158 * pow(entry - 1.0, 3.0) + 1.70158 * pow(entry - 1.0, 2.0)
	var offset: Vector2 = Vector2(screen.x * 0.5 * (1.0 - settle), 0.0)
	var growth: float = lerpf(1.12, 1.0, settle)
	if entry >= 1.0:
		offset.y = sin((_seconds() - CHARACTER_LANDS_MILLISECONDS / 1000.0) * 3.4) * screen.y * 0.007
		growth = 1.0 + 0.006 * sin(_seconds() * 2.1)
	var grown: Vector2 = size * growth
	return Rect2(centre + offset - grown * 0.5, grown)


func _draw_light() -> void:
	# Plain-English implementation:
	# 1. The signature's light.
	# 2. From EYES_IGNITE_MILLISECONDS, each eye ignites: a flare that
	#    swells past full in a tenth of a second with a horizontal glint, then
	#    a steady pulsing gold glow.
	# 3. From GOLD_START_MILLISECONDS, gold sparks stream in from the edges
	#    towards the character, faster than they leave, each a bright head on
	#    a fading streak; they thin out through the hold.
	if _visuals == null:
		return
	var screen: Vector2 = _light.size
	_visuals.awakening_world.draw_signature_light(_light, screen, _seconds(), signature_formed(), _palette())
	var art_rectangle: Rect2 = _character_rectangle() if _visuals.awakening_art != null else Rect2(screen * 0.5, Vector2.ONE)
	if eyes_lit() and _elapsed_milliseconds < FLASH_FULL_MILLISECONDS:
		var since_ignition: float = (_elapsed_milliseconds - EYES_IGNITE_MILLISECONDS) / 1000.0
		var flare: float = 1.6 * smoothstep(0.0, 0.1, since_ignition) - 0.6 * smoothstep(0.1, 0.35, since_ignition)
		var pulse: float = flare + 0.12 * sin(_seconds() * 7.0)
		for eye: Vector2 in _visuals.awakening_eyes:
			var at: Vector2 = art_rectangle.position + art_rectangle.size * eye
			_brush.glow(_light, at, screen.y * 0.03 * pulse, Color(EffectPalette.GOLD, 1.0))
			_light.draw_line(at - Vector2(screen.y * 0.06 * pulse, 0.0), at + Vector2(screen.y * 0.06 * pulse, 0.0), Color(EffectPalette.IVORY, 0.8 * clampf(pulse, 0.0, 1.0)), 3.0)
	if _elapsed_milliseconds >= GOLD_START_MILLISECONDS:
		var target: Vector2 = art_rectangle.get_center()
		var since_gold: float = (_elapsed_milliseconds - GOLD_START_MILLISECONDS) / 1000.0
		for spark: int in range(GOLD_SPARKS):
			var loop_seconds: float = 0.55 + 0.35 * _brush.noise(spark, 1.0)
			var born: float = _brush.noise(spark, 2.0) * 1.2
			if since_gold < born:
				continue
			var cycle: float = fposmod((since_gold - born) / loop_seconds, 1.0)
			var rounds: int = int((since_gold - born) / loop_seconds)
			var thinning: bool = _elapsed_milliseconds > HOLD_START_MILLISECONDS and spark % 3 != 0
			if thinning or rounds > 3:
				continue
			var angle: float = TAU * _brush.noise(spark, 3.0 + rounds)
			var start: Vector2 = target + Vector2(cos(angle), sin(angle)) * screen.length() * 0.6
			var travel: float = cycle * cycle
			var head: Vector2 = start.lerp(target, travel)
			var tail: Vector2 = start.lerp(target, maxf(travel - 0.12, 0.0))
			_light.draw_line(tail, head, Color(EffectPalette.GOLD, 0.6), 4.0)
			_brush.glow(_light, head, 16.0, Color(EffectPalette.IVORY, 1.0))


func _draw_banner() -> void:
	# Plain-English implementation:
	# 1. Nothing before GOLD_START_MILLISECONDS.
	# 2. The banner falls in, large and see-through, shrinking onto its place
	#    in the lower right by BANNER_LANDS_MILLISECONDS (accelerating, like a
	#    slam), squashes a little, and settles.
	# 3. Draw a gold bar edged in ivory, the Artist's emblem at its left, and
	#    "ASCENDED" in ivory outlined in deep gold, sized to fit the bar; a
	#    bright band sweeps along
	#    it once a second during the hold.
	if _visuals == null or _elapsed_milliseconds < GOLD_START_MILLISECONDS:
		return
	var screen: Vector2 = _banner.size
	var falling: float = _beat_share(GOLD_START_MILLISECONDS, BANNER_LANDS_MILLISECONDS)
	var growth: float = lerpf(2.2, 1.0, falling * falling)
	var since_landing: float = (_elapsed_milliseconds - BANNER_LANDS_MILLISECONDS) / 1000.0
	var squash: float = 1.0
	if since_landing >= 0.0:
		squash = 1.0 - 0.08 * sin(clampf(since_landing / 0.15, 0.0, 1.0) * PI)
	var alpha: float = clampf(falling * 1.6, 0.0, 1.0)
	var bar_size: Vector2 = Vector2(screen.x * 0.44, screen.y * 0.14)
	var centre: Vector2 = Vector2(screen.x * 0.73, screen.y * 0.82)
	_banner.draw_set_transform(centre, -0.05, Vector2(growth / squash, growth * squash))
	var bar: Rect2 = Rect2(-bar_size * 0.5, bar_size)
	var deep_gold: Color = EffectPalette.GOLD.darkened(0.55)
	_banner.draw_rect(bar.grow(10.0), Color(EffectPalette.IVORY, alpha))
	_banner.draw_rect(bar, Color(EffectPalette.GOLD, alpha))
	_banner.draw_rect(Rect2(bar.position + Vector2(0.0, bar.size.y * 0.72), Vector2(bar.size.x, bar.size.y * 0.28)), Color(deep_gold, 0.35 * alpha))
	if since_landing >= 0.0:
		var sweep: float = fposmod(since_landing, 1.0)
		var sweep_x: float = lerpf(bar.position.x - 120.0, bar.end.x + 40.0, sweep)
		_banner.draw_colored_polygon(PackedVector2Array([Vector2(sweep_x, bar.position.y), Vector2(sweep_x + 80.0, bar.position.y), Vector2(sweep_x + 40.0, bar.end.y), Vector2(sweep_x - 40.0, bar.end.y)]), Color(EffectPalette.IVORY, 0.35))
	var emblem_size: float = bar_size.y * 0.78
	_visuals.awakening_world.draw_emblem(_banner, Vector2(bar.position.x + emblem_size * 0.75, 0.0), emblem_size, _palette())
	var font: Font = ThemeDB.fallback_font
	var text_left: float = bar.position.x + emblem_size * 1.5
	var text_width: float = bar.end.x - text_left - 20.0
	var measured: float = font.get_string_size(BANNER_TEXT, HORIZONTAL_ALIGNMENT_LEFT, -1, BANNER_FONT_SIZE).x
	var font_size: int = mini(BANNER_FONT_SIZE, int(BANNER_FONT_SIZE * text_width / maxf(measured, 1.0)))
	var baseline: Vector2 = Vector2(text_left, font_size * 0.36)
	_banner.draw_string_outline(font, baseline, BANNER_TEXT, HORIZONTAL_ALIGNMENT_CENTER, text_width, font_size, 18, Color(deep_gold, alpha))
	_banner.draw_string(font, baseline, BANNER_TEXT, HORIZONTAL_ALIGNMENT_CENTER, text_width, font_size, Color(EffectPalette.IVORY, alpha))
	_banner.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_flash() -> void:
	# Plain-English implementation:
	# 1. The banner's impact flash: ivory over the whole screen for two
	#    frames as it lands.
	# 2. The white-gold flash back to the table at its strength.
	if not _is_playing:
		return
	var screen: Rect2 = Rect2(Vector2.ZERO, _flash.size)
	var since_banner: int = _elapsed_milliseconds - BANNER_LANDS_MILLISECONDS
	if since_banner >= 0 and since_banner < IMPACT_FLASH_MILLISECONDS:
		_flash.draw_rect(screen, Color(EffectPalette.IVORY, 0.55))
	var strength: float = flash_strength()
	if strength > 0.0:
		_flash.draw_rect(screen, Color(FLASH_COLOUR, strength))
