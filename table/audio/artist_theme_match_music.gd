class_name ArtistThemeMatchMusic
extends MatchMusic

## Plays one of the two Artists' themes (ArtistVisuals.theme_music) through a
## single AudioStreamPlayer, so two themes can never sound together. Each
## theme loops through its import settings: once through its intro, then its
## body from the loop offset, forever.

## Mixed with the match seed before drawing, so the theme says nothing about
## the engine's own draws from that seed (the coin flip for the first player).
const CHOICE_SALT: StringName = &"match music"

var _visuals: VisualsCatalog
var _player: AudioStreamPlayer


## `player` is in the scene tree, owned by the composition root.
func _init(visuals: VisualsCatalog, player: AudioStreamPlayer) -> void:
	# Plain-English implementation:
	# 1. Keep the visuals catalog and the player.
	_visuals = visuals
	_player = player


func start_for_match(setup: MatchSetup) -> void:
	# Plain-English implementation:
	# 1. Stop whatever is playing.
	# 2. Choose the theme for the setup (_theme_for).
	# 3. When there is one, give it to the player and play it from the start.
	stop()
	var theme: AudioStream = _theme_for(setup)
	if theme == null:
		return
	_player.stream = theme
	_player.play()


func stop() -> void:
	# Plain-English implementation:
	# 1. Stop the player and forget its stream.
	_player.stop()
	_player.stream = null


func is_playing() -> bool:
	# Plain-English implementation:
	# 1. Return whether the player has a stream and is playing it.
	return _player.stream != null and _player.playing


func playing_theme() -> AudioStream:
	# Plain-English implementation:
	# 1. Return the player's stream while it plays, otherwise null.
	return _player.stream if is_playing() else null


func _theme_for(setup: MatchSetup) -> AudioStream:
	# Plain-English implementation:
	# 1. Gather the themes of Player 1's and Player 2's Artists, in that
	#    order, leaving out an Artist without visuals or without a theme.
	# 2. None: return null.
	# 3. Otherwise seed a generator with the hash of the setup's random seed
	#    and CHOICE_SALT, draw an index below the number of themes, and return
	#    that theme.
	var themes: Array[AudioStream] = []
	for artist_id: StringName in [setup.player_one_artist_id, setup.player_two_artist_id]:
		var visuals: ArtistVisuals = _visuals.artist_visuals(artist_id)
		if visuals != null and visuals.theme_music != null:
			themes.append(visuals.theme_music)
	if themes.is_empty():
		return null
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = hash([setup.random_seed, CHOICE_SALT])
	return themes[generator.randi_range(0, themes.size() - 1)]
