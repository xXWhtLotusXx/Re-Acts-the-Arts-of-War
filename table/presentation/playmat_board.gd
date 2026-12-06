class_name PlaymatBoard
extends BoardDisplay

## The board as two flat playmat meshes meeting at the middle line, with a
## zone grid matching the art's 5 × 3 squares on each, and token and tile
## pieces built in code (Ink, Scale, Frenzy and Block as small 3D tokens).
## Player 0 sits at the near edge (row 0 is their back row), player 1 at the
## far edge.

## One zone's side, in metres of table space.
const ZONE_SIZE: float = 0.1
## The share of a playmat's width the zone grid covers, and where it starts,
## measured on the mod's art (a 5 × 3 grid between two card areas).
const GRID_LEFT_SHARE: float = 0.1875
const GRID_WIDTH_SHARE: float = 0.625

var _near_mat: MeshInstance3D
var _far_mat: MeshInstance3D
## Zone -> the token pieces lying in it, and what they show.
var _zone_token_pieces: Dictionary[Vector2i, Node3D] = {}
var _zone_tokens: Dictionary[Vector2i, Dictionary] = {}
var _zone_tiles: Dictionary[Vector2i, Node3D] = {}


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build the two mat meshes: each a plane as wide as the whole mat (grid
	#    plus card areas) and as deep as three zones, its grid lined up with
	#    the zones; the far one turned half a turn to face its player.
	assert(false, "not implemented: step 4.2")


func show_mats(near_mat: Texture2D, far_mat: Texture2D) -> void:
	# Plain-English implementation:
	# 1. Give the near mesh a material showing near_mat and the far mesh one
	#    showing far_mat (unshaded enough to read, with a little roughness).
	assert(false, "not implemented: step 4.2")


func zone_position(zone: Vector2i) -> Vector3:
	# Plain-English implementation:
	# 1. x runs across the board from column 0 on player 0's left; z runs from
	#    player 0's back row (nearest the camera) to player 1's; both centred
	#    on the board's middle. Return that point on the mats' surface.
	assert(false, "not implemented: step 4.2")
	return Vector3.ZERO


func show_zone_tokens(zone: Vector2i, tokens: Dictionary[StringName, int]) -> void:
	# Plain-English implementation:
	# 1. Free the zone's old token pieces.
	# 2. For each token kind with a count above zero, stack that many small
	#    pieces of the token's colour and shape in the zone, beside the centre
	#    where a standee stands.
	# 3. Keep a copy of what is shown.
	assert(false, "not implemented: step 4.2")


func show_zone_tile(zone: Vector2i, tile_id: StringName) -> void:
	# Plain-English implementation:
	# 1. Free the zone's old tile; lay a flat tile piece in the zone unless
	#    tile_id is empty.
	assert(false, "not implemented: step 4.2")


func zone_tokens_shown(zone: Vector2i) -> Dictionary[StringName, int]:
	# Plain-English implementation:
	# 1. Return a copy of what the zone shows, or an empty dictionary.
	assert(false, "not implemented: step 4.2")
	return {}
