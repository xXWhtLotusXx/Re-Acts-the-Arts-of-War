class_name TableSceneForTests
extends Node3D

## The real 3D table, wired as the composition root wires it, for tests to
## drive: the playmat board, the card rows, the camera, the standees, the
## scene visual effect player, the announcement layer, the Ascension
## sequence and the animated presenter, with the Calligrapher's and the Dancer's real visuals.

const ARTISTS: Array[StringName] = [&"calligrapher", &"dancer"]

var board: PlaymatBoard
var card_rows: TableCardRows
var camera: TableCamera
var characters: Node3D
var effects: SceneVisualEffectPlayer
var announcements: TableAnnouncementLayer
var ascension: ArtistAwakeningSequence
var visuals: VisualsCatalog
var presenter: MatchPresenter


func _ready() -> void:
	# Plain-English implementation:
	# 1. Load the visuals catalog for ARTISTS.
	# 2. Add the board, the card rows, the camera, a node for the characters,
	#    the effect player, a canvas layer holding the announcement layer, and
	#    the Ascension sequence.
	# 3. Build the standee factory and the animated presenter over them.
	visuals = ResourceVisualsCatalog.new(ARTISTS)
	board = PlaymatBoard.new()
	add_child(board)
	card_rows = TableCardRows.new()
	add_child(card_rows)
	camera = TableCamera.new()
	add_child(camera)
	characters = Node3D.new()
	add_child(characters)
	effects = SceneVisualEffectPlayer.new(visuals, ARTISTS)
	add_child(effects)
	var overlay: CanvasLayer = CanvasLayer.new()
	add_child(overlay)
	announcements = TableAnnouncementLayer.new()
	overlay.add_child(announcements)
	ascension = ArtistAwakeningSequence.new()
	add_child(ascension)
	presenter = AnimatedMatchPresenter.new(board, card_rows, camera, StandeePresentationFactory.new(visuals), characters, effects, announcements, ascension, visuals)


## The characters standing on the board now, by the zone they stand in.
func characters_by_zone() -> Dictionary[Vector2i, CharacterPresentation]:
	# Plain-English implementation:
	# 1. For each character child not on its way out, find the zone whose
	#    position it stands on (within a tenth of a zone) and map that zone to
	#    it.
	var by_zone: Dictionary[Vector2i, CharacterPresentation] = {}
	for child: Node in characters.get_children():
		var character: CharacterPresentation = child as CharacterPresentation
		if character == null or character.is_queued_for_deletion():
			continue
		for column: int in range(Board.WIDTH):
			for row: int in range(Board.DEPTH):
				var zone: Vector2i = Vector2i(column, row)
				if character.position.distance_to(board.zone_position(zone)) < 0.1:
					by_zone[zone] = character
	return by_zone
