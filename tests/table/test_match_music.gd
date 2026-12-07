extends GutTest

## Requirements for the table's music: "only one song should be playing per
## table, per game; the song that plays should be randomly chosen based on the
## Artists that get selected" (the user, recorded in
## docs/vfx/artist_vfx_recipe.md, section 5). No audio device is needed: the
## tests check what was chosen and whether it is playing.

const SEEDS_TRIED: int = 64

var _visuals: VisualsCatalog = ResourceVisualsCatalog.new(TableSceneForTests.ARTISTS)


# Requirement: the theme is one of the two chosen Artists' themes.
func test_the_theme_is_one_of_the_two_artists_themes() -> void:
	# Given the table's music over the real visuals, with nothing playing
	var music: MatchMusic = _new_music()
	# Then no theme plays before a match starts
	assert_false(music.is_playing(), "No theme should play before a match.")
	assert_null(music.playing_theme(), "No theme should be reported before a match.")
	# When a match between the Calligrapher and the Dancer starts
	music.start_for_match(_setup(20261295))
	# Then a theme plays, and it is the Calligrapher's or the Dancer's
	assert_true(music.is_playing(), "A theme should play once the match starts.")
	assert_true(music.playing_theme() in [_theme_of(&"calligrapher"), _theme_of(&"dancer")], "The theme should be one of the two chosen Artists' themes.")


# Requirement: the same match seed always picks the same theme, so recordings
# and replays repeat.
func test_the_same_seed_always_picks_the_same_theme() -> void:
	# Given several match seeds
	var first_music: MatchMusic = _new_music()
	var second_music: MatchMusic = _new_music()
	for match_seed: int in [0, 1, 7, 20261295, -42, 9007199254740991]:
		# When each match is started twice, once on each of two separate music
		#   players
		first_music.start_for_match(_setup(match_seed))
		second_music.start_for_match(_setup(match_seed))
		# Then both play the same theme for the same seed
		assert_eq(second_music.playing_theme(), first_music.playing_theme(), "Seed %d should always pick the same theme." % match_seed)
		# And starting the same match again doesn't change the theme
		var chosen: AudioStream = first_music.playing_theme()
		first_music.start_for_match(_setup(match_seed))
		assert_eq(first_music.playing_theme(), chosen, "Starting seed %d again shouldn't change its theme." % match_seed)


# Requirement: the choice is random over seeds: either Artist's theme can play.
func test_different_seeds_can_pick_either_theme() -> void:
	# Given 64 different match seeds for the Calligrapher against the Dancer
	var music: MatchMusic = _new_music()
	var times_chosen: Dictionary[AudioStream, int] = {_theme_of(&"calligrapher"): 0, _theme_of(&"dancer"): 0}
	# When each match starts
	for match_seed: int in range(SEEDS_TRIED):
		music.start_for_match(_setup(match_seed))
		times_chosen[music.playing_theme()] += 1
	# Then the Calligrapher's theme plays for some seeds and the Dancer's for
	#   others: neither theme is chosen every time
	assert_eq(times_chosen.size(), 2, "Only the two Artists' themes should ever be chosen.")
	assert_gt(times_chosen[_theme_of(&"calligrapher")], 0, "Some seeds should pick the Calligrapher's theme.")
	assert_gt(times_chosen[_theme_of(&"dancer")], 0, "Some seeds should pick the Dancer's theme.")


# Requirement: never two themes at once.
func test_only_one_theme_plays_at_a_time() -> void:
	# Given a match whose seed picks the Calligrapher's theme, playing
	var music: MatchMusic = _new_music()
	music.start_for_match(_setup(_seed_picking(_theme_of(&"calligrapher"))))
	assert_eq(music.playing_theme(), _theme_of(&"calligrapher"), "The first match should play the Calligrapher's theme.")
	# When a new match starts whose seed picks the Dancer's theme, without
	#   stopping the first
	music.start_for_match(_setup(_seed_picking(_theme_of(&"dancer"))))
	# Then the Dancer's theme plays, and the Calligrapher's doesn't
	assert_eq(music.playing_theme(), _theme_of(&"dancer"), "The new match's theme should play.")
	# And only one player in the scene tree is playing
	var playing_streams: Array[AudioStream] = []
	for player: Node in get_tree().root.find_children("*", "AudioStreamPlayer", true, false):
		if (player as AudioStreamPlayer).playing:
			playing_streams.append((player as AudioStreamPlayer).stream)
	assert_eq(playing_streams, [_theme_of(&"dancer")] as Array[AudioStream], "Only the new match's theme should be sounding.")


# Requirement: the theme stops when the match ends or a new lobby starts.
func test_stopping_ends_the_theme() -> void:
	# Given a match's theme playing
	var music: MatchMusic = _new_music()
	music.start_for_match(_setup(20261295))
	assert_true(music.is_playing(), "The match's theme should be playing.")
	# When the music is stopped (the match ended, or a new lobby started)
	music.stop()
	# Then nothing plays and no theme is reported
	assert_false(music.is_playing(), "Nothing should play once stopped.")
	assert_null(music.playing_theme(), "No theme should be reported once stopped.")
	# And stopping again changes nothing
	music.stop()
	assert_false(music.is_playing(), "Stopping twice should leave nothing playing.")
	# And the next match's theme plays again
	music.start_for_match(_setup(20261311))
	assert_true(music.is_playing(), "The next match's theme should play.")


# Requirement: each theme loops seamlessly: its intro once, then its body from
# its loop offset (assets/audio/music/README.md).
func test_each_theme_loops_from_its_loop_offset() -> void:
	# Given the Calligrapher's and the Dancer's visuals
	var expected_offsets: Dictionary[StringName, float] = {&"calligrapher": 11.64966, &"dancer": 8.80431}
	for artist_id: StringName in expected_offsets:
		# Then each has an Ogg Vorbis theme that loops
		var theme: AudioStreamOggVorbis = _theme_of(artist_id) as AudioStreamOggVorbis
		assert_not_null(theme, "The %s should have an Ogg Vorbis theme." % artist_id)
		if theme == null:
			continue
		assert_true(theme.loop, "The %s's theme should loop." % artist_id)
		# And it loops from its body's start, not from the very beginning
		assert_almost_eq(theme.loop_offset, expected_offsets[artist_id], 0.00001, "The %s's theme should loop from the start of its body." % artist_id)
		assert_gt(theme.loop_offset, 0.0, "The %s's theme shouldn't replay its intro." % artist_id)


# --- Helpers ---

## The table's music over the real visuals, with its own player in the tree
## (freed after the test).
func _new_music() -> MatchMusic:
	# Plain-English implementation:
	# 1. Add a new AudioStreamPlayer to the tree, freed after the test.
	# 2. Return the music over the visuals and that player.
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	add_child_autofree(player)
	return ArtistThemeMatchMusic.new(_visuals, player)


## The Calligrapher (Player 1) against the Dancer under `match_seed`.
func _setup(match_seed: int) -> MatchSetup:
	# Plain-English implementation:
	# 1. Return a setup with those Artists, the seed and a coin flip.
	return MatchSetup.new(&"calligrapher", &"dancer", match_seed, RuleSettings.new(RuleSettings.FirstPlayerSelection.COIN_FLIP))


func _theme_of(artist_id: StringName) -> AudioStream:
	# Plain-English implementation:
	# 1. Return the Artist's theme from the visuals.
	return _visuals.artist_visuals(artist_id).theme_music


## The first seed below SEEDS_TRIED whose match plays `theme`.
func _seed_picking(theme: AudioStream) -> int:
	# Plain-English implementation:
	# 1. Start each seed's match on a scratch music until one plays the theme,
	#    and return that seed.
	# 2. None: fail the test and return -1.
	var music: MatchMusic = _new_music()
	for match_seed: int in range(SEEDS_TRIED):
		music.start_for_match(_setup(match_seed))
		if music.playing_theme() == theme:
			music.stop()
			return match_seed
	fail_test("Some seed below %d should pick %s." % [SEEDS_TRIED, theme.resource_path])
	return -1
