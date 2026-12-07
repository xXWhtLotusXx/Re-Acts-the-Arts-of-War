class_name TableCardRows
extends CardRowsDisplay

## The React Chain and the Masterpiece row as two columns of five 3D card
## slots beside the board, cards lying face up, each edged in its owner's
## colour. The chain is on the right, slot 1 nearest player 0. The
## Masterpiece is on the left, its cards turned sideways and touching edge to
## edge, slot 0 nearest player 0, so a player's three cards in order join into
## one mural (the maintainer, 2026-12-06: they are laid out in landscape).

const SLOT_COUNT: int = 5
## Large enough to read on a TV (the user found smaller ones hard to see).
const CARD_SIZE: Vector2 = Vector2(1.08, 1.5)
const SLOT_SPACING: float = 1.6
## Turned Masterpiece cards touch, with only a hairline between them.
const MASTERPIECE_SPACING: float = 1.11
## How far beside the board each column lies, in zones from its middle: just
## off the mats' edges (4 zones out).
const CHAIN_COLUMN_X: float = 4.85
const MASTERPIECE_COLUMN_X: float = -4.85
const EDGE_WIDTH: float = 0.05
const OUTLINE_COLOUR: Color = Color(1.0, 1.0, 1.0, 0.18)

var _chain_cards: Dictionary[int, Node3D] = {}
var _chain_owners: Dictionary[int, int] = {}
var _chain_faces: Dictionary[int, Texture2D] = {}
var _masterpiece_cards: Dictionary[int, Node3D] = {}
var _masterpiece_owners: Dictionary[int, int] = {}
var _masterpiece_faces: Dictionary[int, Texture2D] = {}


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build five faint slot outlines in each column, and a title at the far
	#    end of each (the near end is at the screen's edge): "React Chain" and
	#    "Masterpiece".
	for slot_index: int in range(SLOT_COUNT):
		add_child(_outline_at(chain_slot_position(slot_index + 1)))
		var masterpiece_outline: MeshInstance3D = _outline_at(masterpiece_slot_position(slot_index))
		masterpiece_outline.rotation.y = PI * 0.5
		add_child(masterpiece_outline)
	add_child(_title("React Chain", Vector3(CHAIN_COLUMN_X, 0.02, _slot_z(SLOT_COUNT - 1) - CARD_SIZE.y * 0.5 - 0.25)))
	add_child(_title("Masterpiece", Vector3(MASTERPIECE_COLUMN_X, 0.02, masterpiece_slot_position(SLOT_COUNT - 1).z - CARD_SIZE.x * 0.5 - 0.25)))


func show_chain_card(slot_number: int, face: Texture2D, owner_player: int, owner_colour: Color) -> void:
	# Plain-English implementation:
	# 1. Lay a card showing `face` on the slot, edged in the owner's colour,
	#    replacing any card there; remember its owner.
	remove_chain_card(slot_number)
	var card: Node3D = _card(face, owner_colour)
	card.position = chain_slot_position(slot_number)
	add_child(card)
	_chain_cards[slot_number] = card
	_chain_owners[slot_number] = owner_player
	_chain_faces[slot_number] = face


func remove_chain_card(slot_number: int) -> void:
	# Plain-English implementation:
	# 1. Free that slot's card, if any, and forget its owner.
	if _chain_cards.has(slot_number):
		_chain_cards[slot_number].queue_free()
		_chain_cards.erase(slot_number)
		_chain_owners.erase(slot_number)
		_chain_faces.erase(slot_number)


func clear_chain() -> void:
	# Plain-English implementation:
	# 1. Free every chain card and forget the owners.
	for slot_number: int in _chain_cards.keys():
		remove_chain_card(slot_number)


func show_masterpiece_card(slot: int, face: Texture2D, owner_player: int, owner_colour: Color) -> void:
	# Plain-English implementation:
	# 1. Free the slot's card; when face isn't null, lay one showing it, edged
	#    in the owner's colour and turned a quarter turn so its left edge
	#    faces player 0 (each card continues the mural of the one below it);
	#    remember the owner. Otherwise forget it.
	if _masterpiece_cards.has(slot):
		_masterpiece_cards[slot].queue_free()
		_masterpiece_cards.erase(slot)
		_masterpiece_owners.erase(slot)
		_masterpiece_faces.erase(slot)
	if face == null:
		return
	var card: Node3D = _card(face, owner_colour)
	card.position = masterpiece_slot_position(slot)
	card.rotation.y = PI * 0.5
	add_child(card)
	_masterpiece_cards[slot] = card
	_masterpiece_owners[slot] = owner_player
	_masterpiece_faces[slot] = face


func chain_cards_shown() -> Dictionary[int, int]:
	# Plain-English implementation:
	# 1. Return a copy of chain slot -> owner.
	return _chain_owners.duplicate()


func masterpiece_cards_shown() -> Dictionary[int, int]:
	# Plain-English implementation:
	# 1. Return a copy of Masterpiece slot -> owner.
	return _masterpiece_owners.duplicate()


## Chain slot -> the face it shows, for tests.
func chain_faces_shown() -> Dictionary[int, Texture2D]:
	# Plain-English implementation:
	# 1. Return a copy of chain slot -> face.
	return _chain_faces.duplicate()


## Masterpiece slot -> the face it shows, for tests.
func masterpiece_faces_shown() -> Dictionary[int, Texture2D]:
	# Plain-English implementation:
	# 1. Return a copy of Masterpiece slot -> face.
	return _masterpiece_faces.duplicate()


func chain_slot_position(slot_number: int) -> Vector3:
	# Plain-English implementation:
	# 1. Return the centre of that chain slot (slot 1 nearest player 0).
	return Vector3(CHAIN_COLUMN_X, 0.0, _slot_z(slot_number - 1))


func masterpiece_slot_position(slot: int) -> Vector3:
	# Plain-English implementation:
	# 1. Return the centre of the slot in the Masterpiece column: turned
	#    cards spaced MASTERPIECE_SPACING apart about the board's middle, slot
	#    0 nearest player 0.
	return Vector3(MASTERPIECE_COLUMN_X, 0.0, MASTERPIECE_SPACING * ((SLOT_COUNT - 1) * 0.5 - slot))


func _slot_z(slot_index: int) -> float:
	# Plain-English implementation:
	# 1. Space the five slots evenly about the board's middle, the first
	#    nearest player 0.
	return SLOT_SPACING * ((SLOT_COUNT - 1) * 0.5 - slot_index)


func _card(face: Texture2D, owner_colour: Color) -> Node3D:
	# Plain-English implementation:
	# 1. Return a card lying flat: the face on a plane, over a slightly larger
	#    plane in the owner's colour that shows as its edge.
	var card: Node3D = Node3D.new()
	var edge: MeshInstance3D = _flat_plane(CARD_SIZE + Vector2.ONE * EDGE_WIDTH * 2.0)
	var edge_material: StandardMaterial3D = StandardMaterial3D.new()
	edge_material.albedo_color = owner_colour
	edge_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	edge.material_override = edge_material
	edge.position.y = 0.01
	card.add_child(edge)
	var front: MeshInstance3D = _flat_plane(CARD_SIZE)
	var face_material: StandardMaterial3D = StandardMaterial3D.new()
	face_material.albedo_texture = face
	face_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	front.material_override = face_material
	front.position.y = 0.02
	card.add_child(front)
	return card


func _outline_at(point: Vector3) -> MeshInstance3D:
	# Plain-English implementation:
	# 1. Return a faint flat rectangle the size of a card at the point.
	var outline: MeshInstance3D = _flat_plane(CARD_SIZE + Vector2.ONE * 0.06)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = OUTLINE_COLOUR
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outline.material_override = material
	outline.position = point + Vector3.UP * 0.003
	return outline


func _flat_plane(size: Vector2) -> MeshInstance3D:
	# Plain-English implementation:
	# 1. Return a mesh instance holding a flat plane of that size.
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = size
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = plane
	return instance


func _title(text: String, point: Vector3) -> Label3D:
	# Plain-English implementation:
	# 1. Return a label lying flat on the table at the point, readable from
	#    player 0's side.
	var label: Label3D = Label3D.new()
	label.text = text
	label.font_size = 48
	label.pixel_size = 0.005
	label.rotation_degrees.x = -90.0
	label.position = point
	label.modulate = Color(1.0, 1.0, 1.0, 0.75)
	return label
