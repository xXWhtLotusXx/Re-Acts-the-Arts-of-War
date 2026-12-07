extends GutTest

## Requirements for the table's music: "only one song should be playing per
## table, per game; the song that plays should be randomly chosen based on the
## Artists that get selected" (the user, recorded in
## docs/vfx/artist_vfx_recipe.md, section 5).


# Requirement: the theme is one of the two chosen Artists' themes.
func test_the_theme_is_one_of_the_two_artists_themes() -> void:
	# Given the table's music over the real visuals, with nothing playing
	# Then no theme plays before a match starts
	# When a match between the Calligrapher and the Dancer starts
	# Then a theme plays, and it is the Calligrapher's or the Dancer's
	fail_test("not implemented: step 1")


# Requirement: the same match seed always picks the same theme, so recordings
# and replays repeat.
func test_the_same_seed_always_picks_the_same_theme() -> void:
	# Given several match seeds
	# When each match is started twice, once on each of two separate music
	#   players
	# Then both play the same theme for the same seed
	# And starting the same match again doesn't change the theme
	fail_test("not implemented: step 1")


# Requirement: the choice is random over seeds: either Artist's theme can play.
func test_different_seeds_can_pick_either_theme() -> void:
	# Given 64 different match seeds for the Calligrapher against the Dancer
	# When each match starts
	# Then the Calligrapher's theme plays for some seeds and the Dancer's for
	#   others: neither theme is chosen every time
	fail_test("not implemented: step 1")


# Requirement: never two themes at once.
func test_only_one_theme_plays_at_a_time() -> void:
	# Given a match whose seed picks the Calligrapher's theme, playing
	# When a new match starts whose seed picks the Dancer's theme, without
	#   stopping the first
	# Then the Dancer's theme plays, and the Calligrapher's doesn't
	# And only one player in the scene tree is playing
	fail_test("not implemented: step 1")


# Requirement: the theme stops when the match ends or a new lobby starts.
func test_stopping_ends_the_theme() -> void:
	# Given a match's theme playing
	# When the music is stopped (the match ended, or a new lobby started)
	# Then nothing plays and no theme is reported
	# And stopping again changes nothing
	# And the next match's theme plays again
	fail_test("not implemented: step 1")


# Requirement: each theme loops seamlessly: its intro once, then its body from
# its loop offset (assets/audio/music/README.md).
func test_each_theme_loops_from_its_loop_offset() -> void:
	# Given the Calligrapher's and the Dancer's visuals
	# Then each has an Ogg Vorbis theme that loops
	# And it loops from its body's start (11.64966 s for the Calligrapher,
	#   8.80431 s for the Dancer), not from the very beginning
	fail_test("not implemented: step 1")
