@abstract
class_name MatchMusic
extends RefCounted

## The table's music: one theme for the whole match, chosen from the two
## chosen Artists' themes, looping until the match ends. Never two at once.

## Stops whatever is playing and plays the theme chosen for this match. The
## choice depends only on the setup, so a recording or a replay of the same
## match plays the same theme.
@abstract func start_for_match(setup: MatchSetup) -> void

## Stops the theme; nothing plays until the next match starts.
@abstract func stop() -> void

@abstract func is_playing() -> bool

## The theme playing now, or null when none is.
@abstract func playing_theme() -> AudioStream
