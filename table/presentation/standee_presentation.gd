class_name StandeePresentation
extends CharacterPresentation

## A unit as an upright standee: its front and back art back to back on a
## translucent base in its owner's colour, like the mod's standees and the
## Deluxe acrylics, moved in code: slide, hop for jumps, blink for teleports,
## grey out when exhausted (the user, 2026-12-06), hit flash, Ascend glow
## (vetting rule V24). Every motion is kept as a start, an end and a duration
## and moves only in advance().

enum Travel {
	SLIDE,
	HOP,
	BLINK,
}

const SLIDE_MILLISECONDS: int = 450
const HOP_MILLISECONDS: int = 550
const BLINK_MILLISECONDS: int = 500
const GREY_MILLISECONDS: int = 300
## The glow ring turning on or off holds the next event this long.
const GLOW_MILLISECONDS: int = 250
const FLASH_MILLISECONDS: int = 300
const APPEAR_MILLISECONDS: int = 400
const VANISH_MILLISECONDS: int = 400
## Every standee tilts back this far, so its art faces the camera above the
## table rather than the far wall.
const FACING_TILT_DEGREES: float = 22.0
## The standee's height, in zones.
const HEIGHT: float = 1.5
const HOP_HEIGHT: float = 0.8
const BASE_RADIUS: float = 0.32
const BASE_THICKNESS: float = 0.05
const FLASH_COLOUR: Color = Color(1.0, 0.35, 0.3)
const ART_SHADER: Shader = preload("res://table/presentation/standee_art.gdshader")

var _art: StandeeArt
var _owner_colour: Color
## Scales the art and base together, standing on the base's centre.
var _body: Node3D
## Holds the art, tilted back from the base's top towards the camera.
var _art_holder: Node3D
var _front_material: ShaderMaterial
var _back_material: ShaderMaterial
var _glow: MeshInstance3D
var _token_pieces: Node3D
var _is_exhausted: bool = false
var _is_ascended: bool = false

var _travel_from: Vector3
var _travel_to: Vector3
var _travel: Travel = Travel.SLIDE
var _travel_milliseconds: int = 0
var _travel_elapsed: int = 0
var _greyness_from: float = 0.0
var _greyness_to: float = 0.0
var _grey_elapsed: int = GREY_MILLISECONDS
var _flash_elapsed: int = FLASH_MILLISECONDS
var _scale_from: float = 1.0
var _scale_to: float = 1.0
var _scale_milliseconds: int = 0
var _scale_elapsed: int = 0


func _init(art: StandeeArt, owner_colour: Color) -> void:
	# Plain-English implementation:
	# 1. Keep the art and the owner's colour.
	_art = art
	_owner_colour = owner_colour


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build the front and back quads, sized to the art's shape, back to
	#    back on a holder standing on the base and tilted back
	#    FACING_TILT_DEGREES, the front towards player 0's side (the camera),
	#    drawn with the standee art shader (cut-out edge, grey-out, flash).
	# 2. Build a translucent base tinted with the owner's colour under them,
	#    a glow ring (hidden until Ascended) and a holder for token pieces.
	_body = Node3D.new()
	add_child(_body)
	var front_texture: Texture2D = _art.front
	var width: float = HEIGHT * float(front_texture.get_width()) / max(front_texture.get_height(), 1)
	_front_material = _art_material(front_texture)
	_back_material = _art_material(_art.back if _art.back != null else front_texture)
	_art_holder = Node3D.new()
	_art_holder.position.y = BASE_THICKNESS
	_art_holder.rotation.x = deg_to_rad(-FACING_TILT_DEGREES)
	_body.add_child(_art_holder)
	var front: MeshInstance3D = _quad(Vector2(width, HEIGHT), _front_material)
	front.position = Vector3(0.0, HEIGHT * 0.5, 0.005)
	_art_holder.add_child(front)
	var back: MeshInstance3D = _quad(Vector2(width, HEIGHT), _back_material)
	back.position = Vector3(0.0, HEIGHT * 0.5, -0.005)
	back.rotation.y = PI
	_art_holder.add_child(back)

	var disc: CylinderMesh = CylinderMesh.new()
	disc.top_radius = BASE_RADIUS
	disc.bottom_radius = BASE_RADIUS
	disc.height = BASE_THICKNESS
	var base_material: StandardMaterial3D = StandardMaterial3D.new()
	base_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	base_material.albedo_color = Color(_owner_colour, 0.55)
	base_material.roughness = 0.2
	var base: MeshInstance3D = MeshInstance3D.new()
	base.mesh = disc
	base.material_override = base_material
	base.position.y = BASE_THICKNESS * 0.5
	_body.add_child(base)

	var ring: TorusMesh = TorusMesh.new()
	ring.inner_radius = BASE_RADIUS * 1.1
	ring.outer_radius = BASE_RADIUS * 1.35
	var glow_material: StandardMaterial3D = StandardMaterial3D.new()
	glow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow_material.albedo_color = Color(1.0, 0.85, 0.35, 0.85)
	_glow = MeshInstance3D.new()
	_glow.mesh = ring
	_glow.material_override = glow_material
	_glow.position.y = 0.02
	_glow.visible = false
	add_child(_glow)

	_token_pieces = Node3D.new()
	add_child(_token_pieces)


func stand_at(point: Vector3) -> void:
	# Plain-English implementation:
	# 1. Move there at once, ending any travel.
	position = point
	_travel_from = point
	_travel_to = point
	_travel_elapsed = _travel_milliseconds


func slide_to(point: Vector3) -> int:
	# Plain-English implementation:
	# 1. Start sliding from where it stands to the point over
	#    SLIDE_MILLISECONDS. Return SLIDE_MILLISECONDS.
	return _start_travel(point, Travel.SLIDE, SLIDE_MILLISECONDS)


func hop_to(point: Vector3) -> int:
	# Plain-English implementation:
	# 1. Start a hop along an arc to the point over HOP_MILLISECONDS. Return it.
	return _start_travel(point, Travel.HOP, HOP_MILLISECONDS)


func blink_to(point: Vector3) -> int:
	# Plain-English implementation:
	# 1. Shrink away, move to the point at the halfway mark, and grow back,
	#    over BLINK_MILLISECONDS. Return it.
	return _start_travel(point, Travel.BLINK, BLINK_MILLISECONDS)


func show_exhausted(is_exhausted: bool) -> int:
	# Plain-English implementation:
	# 1. Do nothing (return 0) if already so.
	# 2. Start fading the art to grey, or back to its own colours, over
	#    GREY_MILLISECONDS; remember it; return GREY_MILLISECONDS.
	if is_exhausted == _is_exhausted:
		return 0
	_is_exhausted = is_exhausted
	_greyness_from = greyness_shown()
	_greyness_to = 1.0 if is_exhausted else 0.0
	_grey_elapsed = 0
	return GREY_MILLISECONDS


func flash_hit() -> int:
	# Plain-English implementation:
	# 1. Start a flash of the art to red and back over FLASH_MILLISECONDS.
	#    Return it.
	_flash_elapsed = 0
	return FLASH_MILLISECONDS


func show_ascended(is_ascended: bool) -> int:
	# Plain-English implementation:
	# 1. Do nothing (return 0) if already so.
	# 2. Turn the glow ring on or off; remember it; return GLOW_MILLISECONDS.
	if is_ascended == _is_ascended:
		return 0
	_is_ascended = is_ascended
	_glow.visible = is_ascended
	return GLOW_MILLISECONDS


func appear() -> int:
	# Plain-English implementation:
	# 1. Start growing from nothing to full size over APPEAR_MILLISECONDS.
	#    Return it.
	return _start_scaling(0.0, 1.0, APPEAR_MILLISECONDS)


func vanish() -> int:
	# Plain-English implementation:
	# 1. Start shrinking to nothing over VANISH_MILLISECONDS. Return it.
	return _start_scaling(1.0, 0.0, VANISH_MILLISECONDS)


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Travel: move along the straight line, the hop's arc, or (blinking)
	#    shrink to nothing, jump across at the halfway mark and grow back.
	# 2. Grey: ease the art's greyness towards its aim.
	# 3. Flash: tint the art red, fading back to its own colours.
	# 4. Scale: ease the body's size towards its aim (appear, vanish).
	if _travel_elapsed < _travel_milliseconds:
		_travel_elapsed = min(_travel_elapsed + elapsed_milliseconds, _travel_milliseconds)
		var travel: float = float(_travel_elapsed) / _travel_milliseconds
		match _travel:
			Travel.SLIDE:
				position = _travel_from.lerp(_travel_to, ease(travel, -2.0))
			Travel.HOP:
				position = _travel_from.lerp(_travel_to, travel) + Vector3.UP * HOP_HEIGHT * 4.0 * travel * (1.0 - travel)
			Travel.BLINK:
				position = _travel_from if travel < 0.5 else _travel_to
				_body.scale = Vector3.ONE * absf(travel * 2.0 - 1.0)

	if _grey_elapsed < GREY_MILLISECONDS:
		_grey_elapsed = min(_grey_elapsed + elapsed_milliseconds, GREY_MILLISECONDS)
		var greyness: float = lerpf(_greyness_from, _greyness_to, ease(float(_grey_elapsed) / GREY_MILLISECONDS, -2.0))
		_front_material.set_shader_parameter("greyness", greyness)
		_back_material.set_shader_parameter("greyness", greyness)

	if _flash_elapsed < FLASH_MILLISECONDS:
		_flash_elapsed = min(_flash_elapsed + elapsed_milliseconds, FLASH_MILLISECONDS)
		var tint: Color = FLASH_COLOUR.lerp(Color.WHITE, float(_flash_elapsed) / FLASH_MILLISECONDS)
		_front_material.set_shader_parameter("tint", tint)
		_back_material.set_shader_parameter("tint", tint)

	if _scale_elapsed < _scale_milliseconds:
		_scale_elapsed = min(_scale_elapsed + elapsed_milliseconds, _scale_milliseconds)
		var size: float = lerpf(_scale_from, _scale_to, ease(float(_scale_elapsed) / _scale_milliseconds, -2.0))
		_body.scale = Vector3.ONE * max(size, 0.001)


func show_tokens(tokens: Dictionary[StringName, int]) -> void:
	# Plain-English implementation:
	# 1. Replace the small token pieces ringed around the base with one per
	#    token counted (Ink shows as dark drops).
	for piece: Node in _token_pieces.get_children():
		piece.queue_free()
	var pieces_shown: int = 0
	for token: StringName in KeyOrder.sorted_keys(tokens):
		for count_index: int in range(tokens[token]):
			var drop: SphereMesh = SphereMesh.new()
			drop.radius = 0.06
			drop.height = 0.08
			var material: StandardMaterial3D = StandardMaterial3D.new()
			material.albedo_color = PlaymatBoard.TOKEN_COLOURS.get(token, PlaymatBoard.UNKNOWN_TOKEN_COLOUR)
			var piece: MeshInstance3D = MeshInstance3D.new()
			piece.mesh = drop
			piece.material_override = material
			var angle: float = PI * 0.75 + 0.5 * pieces_shown
			piece.position = Vector3(cos(angle) * BASE_RADIUS * 1.25, 0.05, sin(angle) * BASE_RADIUS * 1.25)
			piece.set_meta(&"token", token)
			_token_pieces.add_child(piece)
			pieces_shown += 1


## Whether the standee is shown as exhausted, for tests.
func is_shown_exhausted() -> bool:
	# Plain-English implementation:
	# 1. Return the remembered exhausted state.
	return _is_exhausted


## How grey the art is drawn now: 0 its own colours, 1 fully grey; for tests.
func greyness_shown() -> float:
	# Plain-English implementation:
	# 1. Return the front art's greyness.
	return _front_material.get_shader_parameter("greyness")


## The tokens shown on the standee, for tests.
func tokens_shown() -> Dictionary[StringName, int]:
	# Plain-English implementation:
	# 1. Count the token pieces ringed around the base by token, from the
	#    token each piece was made for.
	var shown: Dictionary[StringName, int] = {}
	for piece: Node in _token_pieces.get_children():
		if piece.is_queued_for_deletion():
			continue
		var token: StringName = piece.get_meta(&"token")
		shown[token] = shown.get(token, 0) + 1
	return shown


## Whether the Ascended glow is on, for tests.
func is_shown_ascended() -> bool:
	# Plain-English implementation:
	# 1. Return the remembered Ascended state.
	return _is_ascended


## How large the standee is drawn now (1 at full size), for tests.
func size_shown() -> float:
	# Plain-English implementation:
	# 1. Return the body's scale.
	return _body.scale.x


## The art on the front, for tests.
func front_art() -> Texture2D:
	# Plain-English implementation:
	# 1. Return the front texture.
	return _art.front


func _start_travel(point: Vector3, travel: Travel, milliseconds: int) -> int:
	# Plain-English implementation:
	# 1. Start from where the standee stands now, towards the point, in that
	#    style, over that time. Return the time.
	_travel_from = position
	_travel_to = point
	_travel = travel
	_travel_milliseconds = milliseconds
	_travel_elapsed = 0
	return milliseconds


func _start_scaling(from_size: float, to_size: float, milliseconds: int) -> int:
	# Plain-English implementation:
	# 1. Set the body to the starting size and aim for the end size over that
	#    time. Return the time.
	_scale_from = from_size
	_scale_to = to_size
	_scale_milliseconds = milliseconds
	_scale_elapsed = 0
	_body.scale = Vector3.ONE * max(from_size, 0.001)
	return milliseconds


func _art_material(texture: Texture2D) -> ShaderMaterial:
	# Plain-English implementation:
	# 1. Return a material drawing the art with the standee art shader, in
	#    its own colours, untinted.
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = ART_SHADER
	material.set_shader_parameter("art", texture)
	material.set_shader_parameter("greyness", 0.0)
	material.set_shader_parameter("tint", Color.WHITE)
	return material


func _quad(size: Vector2, material: ShaderMaterial) -> MeshInstance3D:
	# Plain-English implementation:
	# 1. Return a mesh instance holding an upright quad of that size.
	var quad: QuadMesh = QuadMesh.new()
	quad.size = size
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = quad
	instance.material_override = material
	return instance
