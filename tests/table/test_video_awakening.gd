extends GutTest

## Requirements for the awakening videos: "for now, just play the reference
## MP4 videos when ascending" (the maintainer). The Ascending Artist's video
## fills the screen between the Masterpiece effect and the Ascend effect. The
## tests check the presentation's own state, not decoded frames.


# Requirement: each implemented Artist's visuals carry their awakening video.
func test_every_artist_has_an_awakening_video() -> void:
	# Given the real visuals for the Calligrapher and the Dancer
	# When each Artist's awakening video is read
	# Then each is an Ogg Theora video of its own
	# And an Artist without visuals has no video to read
	fail_test("not implemented: step 1")


# Requirement: the Ascending Artist's own video is the one that plays.
func test_the_ascending_artists_video_plays() -> void:
	# Given the video awakening on the test table
	# When the Calligrapher Ascends, then later the Dancer
	# Then the player is given the Calligrapher's video, then the Dancer's
	# And never the other Artist's
	fail_test("not implemented: step 1")


# Requirement: the video covers the table only while the Artist Ascends, for
# the video's length.
func test_the_video_shows_only_for_its_length() -> void:
	# Given the video awakening on the test table
	# Then it is hidden before any Ascension
	# When the Dancer Ascends
	# Then it is shown above the table, covering the whole screen, for the
	#   video's length (10 s)
	# And one frame before the end it still shows; at the end it is hidden and
	#   its player stopped
	fail_test("not implemented: step 1")


# Requirement: the presenter shows the Masterpiece effect, then the video,
# and plays the Ascend effect only once the video is over.
func test_ascending_waits_for_the_video() -> void:
	# Given the test table showing a match's first view
	# When an ARTIST_ASCENDED for player 0 is presented and the table advanced
	#   until the video starts
	# Then only the Masterpiece effect played before it
	# And the Ascend effect doesn't start while the video plays
	# And it starts once the video is over
	fail_test("not implemented: step 1")


# Requirement: an Artist without an awakening video skips the awakening
# without an error, rather than showing an empty screen.
func test_an_artist_without_a_video_skips_the_awakening() -> void:
	# Given the video awakening on the test table and visuals with no video
	# When those visuals Ascend
	# Then the awakening takes no time, shows nothing and isn't playing
	fail_test("not implemented: step 1")
