extends Control

## Step S check: proves the phone can read a QR code shown on the table's screen,
## live from its rear camera, with the pinned Native Camera (v3.0) and QR (v1.2)
## plugins. Shows the camera preview and every text read, and prints each read
## as "SCANNER CHECK: ..." so it can be followed with adb logcat. This is a tool's
## entry script, so it creates its own plugin nodes.

## Enough frames skipped that scanning keeps up on a mid-range phone.
const FRAMES_TO_SKIP: int = 5
const FRAME_WIDTH: int = 1280
const FRAME_HEIGHT: int = 720
const LOG_PREFIX: String = "SCANNER CHECK: "

var _camera: NativeCamera
var _qr_reader: QR
var _preview: TextureRect
var _status: Label
var _preview_texture: ImageTexture
var _frames_received: int = 0
var _codes_read: int = 0
var _scans_failed: int = 0
## Each kind of scan failure is logged once, so a frame with no code in view
## doesn't flood the log, but a new kind of problem still shows up. Kinds are
## told apart by description: in QR plugin v1.2 ScanError.get_code() fails (the
## code arrives as a Java object, not an int).
var _failure_kinds_seen: Dictionary[String, bool] = {}


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build the screen.
	# 2. Create the Native Camera plugin node with the frame skip and size settings,
	#    upright frames, and add it as a child.
	# 3. Create the QR plugin node and add it as a child.
	# 4. Connect the permission, frame, read and failure signals to their handlers.
	# 5. Start the camera if permission is already granted; otherwise say so on screen
	#    and ask for it.
	_build_screen()
	_camera = NativeCamera.new()
	_camera.frames_to_skip = FRAMES_TO_SKIP
	_camera.frame_width = FRAME_WIDTH
	_camera.frame_height = FRAME_HEIGHT
	_camera.auto_upright = true
	add_child(_camera)
	_qr_reader = QR.new()
	add_child(_qr_reader)
	_camera.camera_permission_granted.connect(_start_camera)
	_camera.camera_permission_denied.connect(_on_camera_permission_denied)
	_camera.frame_available.connect(_on_frame_available)
	_qr_reader.qr_detected.connect(_on_qr_detected)
	_qr_reader.qr_scan_failed.connect(_on_qr_scan_failed)
	if _camera.has_camera_permission():
		_start_camera()
	else:
		_show("Asking for camera permission...")
		_camera.request_camera_permission()


func _build_screen() -> void:
	# Plain-English implementation:
	# 1. Add a black background filling the screen.
	# 2. Add the camera preview, filling the screen and keeping its aspect centred.
	# 3. Add the status label along the bottom: wrapped, centred, large and outlined.
	var background: ColorRect = ColorRect.new()
	background.color = Color.BLACK
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	_preview = TextureRect.new()
	_preview.set_anchors_preset(Control.PRESET_FULL_RECT)
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(_preview)
	_status = Label.new()
	_status.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_status.offset_top = -260
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 44)
	_status.add_theme_color_override("font_outline_color", Color.BLACK)
	_status.add_theme_constant_override("outline_size", 12)
	add_child(_status)


func _start_camera() -> void:
	# Plain-English implementation:
	# 1. Log every camera and remember the first rear-facing one.
	# 2. Create a feed request, aimed at that rear camera if one was found.
	# 3. Start the camera, tell the user to point it at the QR code, and log it.
	var rear_camera_id: String = ""
	for camera_information: CameraInfo in _camera.get_all_cameras():
		_log("camera %s, front facing: %s, sensor orientation: %d" % [
				camera_information.get_camera_id(), camera_information.is_front_facing(), camera_information.get_sensor_orientation()])
		if rear_camera_id.is_empty() and not camera_information.is_front_facing():
			rear_camera_id = camera_information.get_camera_id()
	var request: FeedRequest = _camera.create_feed_request()
	if not rear_camera_id.is_empty():
		request.set_camera_id(rear_camera_id)
	_camera.start(request)
	_show("Point the camera at the QR code on the computer screen")
	_log("camera started (rear camera id: %s)" % rear_camera_id)


func _on_camera_permission_denied() -> void:
	# Plain-English implementation:
	# 1. Tell the user to allow camera permission in settings, and log the refusal.
	_show("Camera permission was refused. Allow it in Android settings and reopen.")
	_log("camera permission denied")


func _on_frame_available(frame: FrameInfo) -> void:
	# Plain-English implementation:
	# 1. Count the frame and take its image.
	# 2. Create the preview texture when there is none or the size changed; otherwise
	#    update it in place.
	# 3. Hand the image to the QR reader to scan.
	# 4. Log the size of the first frame.
	_frames_received += 1
	var image: Image = frame.get_image()
	if _preview_texture == null or _preview_texture.get_size() != Vector2(image.get_size()):
		_preview_texture = ImageTexture.create_from_image(image)
		_preview.texture = _preview_texture
	else:
		_preview_texture.update(image)
	_qr_reader.scan_qr_image(image)
	if _frames_received == 1:
		_log("first frame: %d x %d" % [image.get_width(), image.get_height()])


func _on_qr_detected(text: String) -> void:
	# Plain-English implementation:
	# 1. Count the read, show the text and the reads so far, and log it.
	_codes_read += 1
	_show("Read: %s\n(%d reads so far)" % [text, _codes_read])
	_log("read \"%s\" (read number %d, after %d frames)" % [text, _codes_read, _frames_received])


func _on_qr_scan_failed(error: ScanError) -> void:
	# Plain-English implementation:
	# 1. Count the failure.
	# 2. Log it only the first time this description of failure is seen.
	_scans_failed += 1
	var description: String = error.get_description()
	if not _failure_kinds_seen.has(description):
		_failure_kinds_seen[description] = true
		_log("scan failed: %s (failure number %d)" % [description, _scans_failed])


func _show(message: String) -> void:
	# Plain-English implementation:
	# 1. Put the message on the status label.
	_status.text = message


func _log(message: String) -> void:
	# Plain-English implementation:
	# 1. Print the message with the scanner check prefix.
	print(LOG_PREFIX + message)
