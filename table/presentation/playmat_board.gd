class_name PlaymatBoard
extends BoardDisplay

## The board as two flat playmat meshes meeting at the middle line, each
## covering its owner's 5 × 3 half, with token and tile pieces built in code.
## Player 0 sits at the near edge (row 0 is their back row), player 1 at the
## far edge; one zone is one unit of table space.

## A mat is 8 zones wide (a card area, the 5-zone grid, a card area) and 4
## deep (the 3-row grid, then the logo strip nearest its player), measured on
## the mod's art.
const MAT_SIZE: Vector2 = Vector2(8.0, 4.0)
const TOKEN_COLOURS: Dictionary[StringName, Color] = {
	&"ink": Color(0.06, 0.04, 0.1),
	&"scale": Color(0.3, 0.85, 1.0),
	&"frenzy": Color(1.0, 0.35, 0.15),
	&"block": Color(0.75, 0.78, 0.82),
}
const UNKNOWN_TOKEN_COLOUR: Color = Color(0.95, 0.95, 0.95)
const TOKEN_RADIUS: float = 0.09
const TOKEN_THICKNESS: float = 0.035

var _near_mat: MeshInstance3D
var _far_mat: MeshInstance3D
## Zone -> the token pieces lying in it, and what they show.
var _zone_token_pieces: Dictionary[Vector2i, Node3D] = {}
var _zone_tokens: Dictionary[Vector2i, Dictionary] = {}
var _zone_tiles: Dictionary[Vector2i, Node3D] = {}
var _zone_tile_ids: Dictionary[Vector2i, StringName] = {}


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build the two mat meshes: each a plane the size of a mat, its grid
	#    edge on the middle line; the near one covering the near half, the far
	#    one turned half a turn to face its player.
	_near_mat = _mat_mesh()
	_near_mat.position = Vector3(0.0, 0.0, MAT_SIZE.y * 0.5)
	add_child(_near_mat)
	_far_mat = _mat_mesh()
	_far_mat.position = Vector3(0.0, 0.0, -MAT_SIZE.y * 0.5)
	_far_mat.rotation.y = PI
	add_child(_far_mat)


func show_mats(near_mat: Texture2D, far_mat: Texture2D) -> void:
	# Plain-English implementation:
	# 1. Give the near mesh a material showing near_mat and the far mesh one
	#    showing far_mat (a little rough, so the TV doesn't glare).
	_near_mat.material_override = _mat_material(near_mat)
	_far_mat.material_override = _mat_material(far_mat)


func zone_position(zone: Vector2i) -> Vector3:
	# Plain-English implementation:
	# 1. x runs across the board from column 0 on player 0's left; z runs from
	#    player 0's back row (nearest the camera) to player 1's; both centred
	#    on the board's middle. Return that point on the mats' surface.
	return Vector3(zone.x - (Board.WIDTH - 1) * 0.5, 0.0, (Board.DEPTH - 1) * 0.5 - zone.y)


func show_zone_tokens(zone: Vector2i, tokens: Dictionary[StringName, int]) -> void:
	# Plain-English implementation:
	# 1. Free the zone's old token pieces.
	# 2. For each token kind with a count above zero, stack that many small
	#    discs of the token's colour in the zone's back corner, one stack per
	#    kind, beside the centre where a standee stands.
	# 3. Keep a copy of what is shown.
	if _zone_token_pieces.has(zone):
		_zone_token_pieces[zone].queue_free()
		_zone_token_pieces.erase(zone)
	var shown: Dictionary[StringName, int] = {}
	for token: StringName in tokens:
		if tokens[token] > 0:
			shown[token] = tokens[token]
	_zone_tokens[zone] = shown
	if shown.is_empty():
		return
	var pieces: Node3D = Node3D.new()
	pieces.position = zone_position(zone)
	add_child(pieces)
	_zone_token_pieces[zone] = pieces
	var stack_index: int = 0
	for token: StringName in KeyOrder.sorted_keys(shown):
		for count_index: int in range(shown[token]):
			var piece: MeshInstance3D = _token_piece(token)
			piece.position = Vector3(-0.32 + 0.21 * stack_index, TOKEN_THICKNESS * (count_index + 0.5) + 0.005, -0.32)
			pieces.add_child(piece)
		stack_index += 1


func show_zone_tile(zone: Vector2i, tile_id: StringName) -> void:
	# Plain-English implementation:
	# 1. Free the zone's old tile; lay a flat see-through tile in the zone
	#    unless tile_id is empty, tinted by the tile's id so different tiles
	#    differ.
	if _zone_tiles.has(zone):
		_zone_tiles[zone].queue_free()
		_zone_tiles.erase(zone)
	_zone_tile_ids.erase(zone)
	if tile_id == &"":
		return
	_zone_tile_ids[zone] = tile_id
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3(0.9, 0.015, 0.9)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color.from_hsv(float(hash(tile_id) % 360) / 360.0, 0.5, 0.9, 0.55)
	var tile: MeshInstance3D = MeshInstance3D.new()
	tile.mesh = box
	tile.material_override = material
	tile.position = zone_position(zone) + Vector3.UP * 0.01
	add_child(tile)
	_zone_tiles[zone] = tile


func zone_tile_shown(zone: Vector2i) -> StringName:
	# Plain-English implementation:
	# 1. Return the zone's tile id, or &"" when it has none.
	return _zone_tile_ids.get(zone, &"")


func zone_tokens_shown(zone: Vector2i) -> Dictionary[StringName, int]:
	# Plain-English implementation:
	# 1. Return a copy of what the zone shows, or an empty dictionary.
	var shown: Dictionary[StringName, int] = {}
	if _zone_tokens.has(zone):
		shown.assign(_zone_tokens[zone])
	return shown


## The texture each half shows, for tests: [near, far].
func mats_shown() -> Array[Texture2D]:
	# Plain-English implementation:
	# 1. Return each mat's texture, or null where none is shown yet.
	var mats: Array[Texture2D] = []
	for mat: MeshInstance3D in [_near_mat, _far_mat]:
		var material: StandardMaterial3D = mat.material_override as StandardMaterial3D
		mats.append(material.albedo_texture if material != null else null)
	return mats


## How far each half is turned about the vertical, in radians: [near, far].
func mat_turns() -> Array[float]:
	# Plain-English implementation:
	# 1. Return each mat mesh's rotation about the vertical.
	return [_near_mat.rotation.y, _far_mat.rotation.y]


func _mat_mesh() -> MeshInstance3D:
	# Plain-English implementation:
	# 1. Return a mesh instance holding a plane the size of a mat.
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = MAT_SIZE
	var mat: MeshInstance3D = MeshInstance3D.new()
	mat.mesh = plane
	return mat


func _mat_material(texture: Texture2D) -> StandardMaterial3D:
	# Plain-English implementation:
	# 1. Return a slightly rough material showing the texture, filtered with
	#    mipmaps so the large art stays sharp without shimmering.
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = texture
	material.roughness = 0.85
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return material


func _token_piece(token: StringName) -> MeshInstance3D:
	# Plain-English implementation:
	# 1. Return a small disc in the token's colour (six-sided for a Scale or a
	#    Block, round otherwise).
	var disc: CylinderMesh = CylinderMesh.new()
	disc.top_radius = TOKEN_RADIUS
	disc.bottom_radius = TOKEN_RADIUS
	disc.height = TOKEN_THICKNESS
	disc.radial_segments = 6 if token in [&"scale", &"block"] else 20
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = TOKEN_COLOURS.get(token, UNKNOWN_TOKEN_COLOUR)
	material.roughness = 0.4
	var piece: MeshInstance3D = MeshInstance3D.new()
	piece.mesh = disc
	piece.material_override = material
	return piece
