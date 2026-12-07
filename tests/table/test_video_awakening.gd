extends GutTest

## Requirements for the awakening videos: "for now, just play the reference
## MP4 videos when ascending" (the maintainer). The Ascending Artist's video
## fills the screen between the Masterpiece effect and the Ascend effect. The
## tests check the presentation's own state, not decoded frames.

## The reference clips are 10 seconds long.
const VIDEO_MILLISECONDS: int = 10000

var _visuals: VisualsCatalog = ResourceVisualsCatalog.new(TableSceneForTests.ARTISTS)


# Requirement: each implemented Artist's visuals carry their awakening video.
func test_every_artist_has_an_awakening_video() -> void:
	# Given the real visuals for the Calligrapher and the Dancer
	# When each Artist's awakening video is read
	var calligrapher_video: VideoStream = _video_of(&"calligrapher")
	var dancer_video: VideoStream = _video_of(&"dancer")
	# Then each is an Ogg Theora video of its own
	assert_true(calligrapher_video is VideoStreamTheora, "The Calligrapher's visuals should carry an Ogg Theora awakening video.")
	assert_true(dancer_video is VideoStreamTheora, "The Dancer's visuals should carry an Ogg Theora awakening video.")
	assert_ne(calligrapher_video, dancer_video, "Each Artist should have their own awakening video.")
	# And an Artist without visuals has no video to read
	assert_false(_visuals.has_artist_visuals(&"painter"), "An Artist not implemented should have no visuals, so no video.")


# Requirement: the Ascending Artist's own video is the one that plays.
func test_the_ascending_artists_video_plays() -> void:
	# Given the video awakening on the test table
	var table: TableSceneForTests = _new_table()
	# When the Calligrapher Ascends
	table.video_awakening.play(_visuals.artist_visuals(&"calligrapher"))
	# Then the player is given the Calligrapher's video, never the Dancer's
	assert_eq(table.video_awakening.playing_video(), _video_of(&"calligrapher"), "The Calligrapher's Ascension should play the Calligrapher's video.")
	assert_ne(table.video_awakening.playing_video(), _video_of(&"dancer"), "The Calligrapher's Ascension shouldn't play the Dancer's video.")
	# When it ends and the Dancer Ascends later
	table.video_awakening.advance(VIDEO_MILLISECONDS)
	table.video_awakening.play(_visuals.artist_visuals(&"dancer"))
	# Then the player is given the Dancer's video, never the Calligrapher's
	assert_eq(table.video_awakening.playing_video(), _video_of(&"dancer"), "The Dancer's Ascension should play the Dancer's video.")
	assert_ne(table.video_awakening.playing_video(), _video_of(&"calligrapher"), "The Dancer's Ascension shouldn't play the Calligrapher's video.")


# Requirement: the video covers the table only while the Artist Ascends, for
# the video's length.
func test_the_video_shows_only_for_its_length() -> void:
	# Given the video awakening on the test table
	var table: TableSceneForTests = _new_table()
	# Then it is hidden before any Ascension
	assert_false(table.video_awakening.visible, "The video should be hidden before any Ascension.")
	assert_false(table.video_awakening.is_playing(), "Nothing should be playing before any Ascension.")
	# When the Dancer Ascends
	var length: int = table.video_awakening.play(_visuals.artist_visuals(&"dancer"))
	# Then it is shown above the table, covering the whole screen, for the
	#   video's length (10 s)
	assert_eq(length, VIDEO_MILLISECONDS, "The awakening should last as long as the video.")
	assert_true(table.video_awakening.visible, "The video should show while the Artist Ascends.")
	assert_true(table.video_awakening.is_video_playing(), "The video should be playing from its start.")
	assert_gt(table.video_awakening.layer, 1, "The video should be drawn above the table and its overlay.")
	assert_eq(table.video_awakening.video_rectangle(), table.get_viewport().get_visible_rect(), "The video should cover the whole screen.")
	# And one frame before the end it still shows; at the end it is hidden and
	#   its player stopped
	table.video_awakening.advance(length - 1)
	assert_true(table.video_awakening.visible, "The video should still show just before its end.")
	assert_true(table.video_awakening.is_playing(), "The awakening should still be playing just before its end.")
	table.video_awakening.advance(1)
	assert_false(table.video_awakening.visible, "The video should be hidden once its length has passed.")
	assert_false(table.video_awakening.is_playing(), "The awakening should be over once its length has passed.")
	assert_false(table.video_awakening.is_video_playing(), "The player should be stopped once the awakening is over.")


# Requirement: the presenter shows the Masterpiece effect, then the video,
# and plays the Ascend effect only once the video is over.
func test_ascending_waits_for_the_video() -> void:
	# Given the test table showing a match's first view
	var table: TableSceneForTests = _new_table()
	table.presenter.show_view(ScriptedTableMatch.new().first_view())
	# When an ARTIST_ASCENDED for player 0 is presented and the table advanced
	#   until the video starts
	var ascended: GameEvent = GameEvent.new()
	ascended.kind = GameEvent.Kind.ARTIST_ASCENDED
	ascended.public_details = {"player": 0, "completed_slots": [0, 1, 2]}
	ascended.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	table.presenter.present([ascended], null)
	var frames: int = 0
	while not table.video_awakening.is_playing() and frames < 500:
		table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
		frames += 1
	# Then only the Masterpiece effect played before it
	assert_true(frames < 500, "The video should start after the Masterpiece effect.")
	assert_eq(table.effects.effects_started(), ["MASTERPIECE_COMPLETED"] as Array[String], "Only the Masterpiece effect should have played before the video.")
	# And the Ascend effect doesn't start while the video plays
	var video_frames: int = 0
	var started_during_video: Array[String] = []
	while table.video_awakening.is_playing() and video_frames < 1000:
		started_during_video = table.effects.effects_started()
		table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
		video_frames += 1
	assert_eq(started_during_video, ["MASTERPIECE_COMPLETED"] as Array[String], "The Ascend effect shouldn't start while the video plays.")
	assert_almost_eq(video_frames * ScriptedTableMatch.FRAME_MILLISECONDS, VIDEO_MILLISECONDS, ScriptedTableMatch.FRAME_MILLISECONDS, "The presenter should hold the table for the whole video.")
	# And it starts once the video is over
	frames = 0
	while not table.presenter.is_idle() and frames < ScriptedTableMatch.MOST_FRAMES_PER_ANSWER:
		table.presenter.advance(ScriptedTableMatch.FRAME_MILLISECONDS)
		frames += 1
	assert_eq(table.effects.effects_started(), ["MASTERPIECE_COMPLETED", "ASCEND"] as Array[String], "The Ascend effect should play once the video is over.")
	assert_false(table.video_awakening.visible, "The video should be hidden when the table is idle.")


# Requirement: an Artist without an awakening video skips the awakening
# without an error, rather than showing an empty screen.
func test_an_artist_without_a_video_skips_the_awakening() -> void:
	# Given the video awakening on the test table and visuals with no video
	var table: TableSceneForTests = _new_table()
	var without_video: ArtistVisuals = ArtistVisuals.new()
	without_video.artist_id = &"painter"
	# When those visuals Ascend
	var length: int = table.video_awakening.play(without_video)
	# Then the awakening takes no time, shows nothing and isn't playing
	assert_eq(length, 0, "An Artist without a video should take no time to awaken.")
	assert_false(table.video_awakening.visible, "Nothing should show for an Artist without a video.")
	assert_false(table.video_awakening.is_playing(), "No awakening should play for an Artist without a video.")
	assert_false(table.video_awakening.is_video_playing(), "The player shouldn't play for an Artist without a video.")


func _new_table() -> TableSceneForTests:
	# Plain-English implementation:
	# 1. Add the real test table, with the video awakening, to the tree
	#    (freed after the test) and return it.
	var table: TableSceneForTests = TableSceneForTests.new(TableSceneForTests.Awakening.VIDEO)
	add_child_autofree(table)
	return table


func _video_of(artist_id: StringName) -> VideoStream:
	# Plain-English implementation:
	# 1. The Artist's awakening video from the real visuals.
	return _visuals.artist_visuals(artist_id).awakening_video
