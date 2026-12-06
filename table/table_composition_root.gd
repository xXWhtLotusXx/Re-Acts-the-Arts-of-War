class_name TableCompositionRoot
extends Node

## The table app's composition root: the one place that creates the table's
## concrete classes and wires them together. It runs the match through the
## MatchCoordinator, shows the lobby until the match starts, then the 3D table,
## and passes every frame's elapsed milliseconds to everything that moves.

const IMPLEMENTED_ARTISTS: Array[StringName] = [&"calligrapher", &"dancer"]

var _coordinator: MatchCoordinator
var _join_method: JoinMethod
var _lobby: LobbyDisplay
var _controls: TableControls
var _table: Node3D
var _presenter: MatchPresenter
var _shown_stage: MatchCoordinator.Stage = MatchCoordinator.Stage.WAITING_FOR_CREATOR
var _has_shown_first_view: bool = false


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build the card catalog and the visuals catalog for IMPLEMENTED_ARTISTS.
	# 2. Build the rules engine and match session, random session secrets, the
	#    local network table host and finder, the QR code join method and the
	#    phone controller factory, and the MatchCoordinator over them.
	# 3. Build the lobby screen and the table controls, and the 3D table: the
	#    playmat board, the card rows, the camera, the character parent, the
	#    scene visual effect player and the announcement layer; then the
	#    standee factory and the animated presenter over them. Hide the table.
	# 4. Connect the table controls' requests to the coordinator's
	#    remove_seat, end_match and new_lobby.
	# 5. Open the coordinator; on failure show it on the lobby screen.
	assert(false, "not implemented: step 4.1")


func _process(delta: float) -> void:
	# Plain-English implementation:
	# 1. Turn delta into whole milliseconds and poll the coordinator with them.
	# 2. Before the match: show the lobby summary and the QR text the join
	#    method makes from the coordinator's ticket.
	# 3. When the match starts: hide the lobby, show the table, and show the
	#    first table view at once.
	# 4. During the match: when events arrived since the last frame, present
	#    them with the table view after them (never an empty batch, so the
	#    presenter settles only after real changes); advance the presenter
	#    every frame.
	# 5. When the coordinator goes back to a lobby stage (the match was ended
	#    or a new lobby started): hide the table and show the lobby again.
	# 6. Update the table controls for the coordinator's summary.
	assert(false, "not implemented: step 4.1")


func _exit_tree() -> void:
	# Plain-English implementation:
	# 1. Close the coordinator, so phones are told and sockets released.
	assert(false, "not implemented: step 4.1")
