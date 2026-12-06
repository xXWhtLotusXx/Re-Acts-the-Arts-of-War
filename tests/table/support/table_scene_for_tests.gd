class_name TableSceneForTests
extends Node3D

## The real 3D table, wired as the composition root wires it, for tests to
## drive: the playmat board, the card rows, the camera, the standees, the
## scene visual effect player, the announcement layer and the animated
## presenter, with the Calligrapher's and the Dancer's real visuals.

const ARTISTS: Array[StringName] = [&"calligrapher", &"dancer"]

var board: PlaymatBoard
var card_rows: TableCardRows
var camera: TableCamera
var characters: Node3D
var effects: SceneVisualEffectPlayer
var announcements: TableAnnouncementLayer
var visuals: VisualsCatalog
var presenter: MatchPresenter


func _ready() -> void:
	# Plain-English implementation:
	# 1. Load the visuals catalog for ARTISTS.
	# 2. Add the board, the card rows, the camera, a node for the characters,
	#    the effect player, and a canvas layer holding the announcement layer.
	# 3. Build the standee factory and the animated presenter over them.
	assert(false, "not implemented: step 4.2")


## The characters standing on the board now, by the zone they stand in.
func characters_by_zone() -> Dictionary[Vector2i, CharacterPresentation]:
	# Plain-English implementation:
	# 1. For each character child, find the zone whose position it stands on
	#    (within half a zone) and map that zone to it.
	assert(false, "not implemented: step 4.2")
	return {}
