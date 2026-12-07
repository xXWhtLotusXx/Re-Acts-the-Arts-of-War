class_name TableSceneForTests
extends Node3D

## The real 3D table, wired as the composition root wires it, for tests to
## drive: the playmat board, the card rows, the camera, the standees, the
## scene visual effect player, the announcement layer, the Ascension
## presentation and the animated presenter, with the Calligrapher's and the Dancer's real visuals.

## Which Ascension presentation the table is wired with.
enum Awakening {
	## Each Artist's awakening video, as the composition root wires it now.
	VIDEO,
	## The code-built ArtistAwakeningSequence, kept for when it returns.
	CODE_BUILT,
}

const ARTISTS: Array[StringName] = [&"calligrapher", &"dancer"]

var board: PlaymatBoard
var card_rows: TableCardRows
var camera: TableCamera
var characters: Node3D
var effects: SceneVisualEffectPlayer
var announcements: TableAnnouncementLayer
## The code-built sequence, on a CODE_BUILT table; null otherwise.
var ascension: ArtistAwakeningSequence
## The video awakening, on a VIDEO table; null otherwise.
var video_awakening: VideoAwakeningPresentation
var visuals: VisualsCatalog
var presenter: MatchPresenter
var _awakening: Awakening


func _init(awakening: Awakening = Awakening.VIDEO) -> void:
	# Plain-English implementation:
	# 1. Keep which Ascension presentation to wire.
	_awakening = awakening


func _ready() -> void:
	# Plain-English implementation:
	# 1. Load the visuals catalog for ARTISTS.
	# 2. Add the board, the card rows, the camera, a node for the characters,
	#    the effect player, a canvas layer holding the announcement layer, and
	#    the Ascension presentation chosen: the video awakening or the
	#    code-built sequence.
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
	var chosen_ascension: AscensionPresentation
	if _awakening == Awakening.CODE_BUILT:
		ascension = ArtistAwakeningSequence.new()
		chosen_ascension = ascension
	else:
		video_awakening = VideoAwakeningPresentation.new()
		chosen_ascension = video_awakening
	add_child(chosen_ascension)
	presenter = AnimatedMatchPresenter.new(board, card_rows, camera, StandeePresentationFactory.new(visuals), characters, effects, announcements, chosen_ascension, visuals)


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
