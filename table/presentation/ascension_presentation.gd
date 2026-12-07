@abstract
class_name AscensionPresentation
extends CanvasLayer

## The full-screen awakening an Artist gets when they Ascend, covering the
## table until it returns to it: the code-built sequence
## (docs/vfx/artist_vfx_recipe.md, section 4) or, for now, the Artist's
## awakening video. Its time is counted only by advance(), like every effect.

## Starts the awakening for the Artist with these visuals. Returns how many
## milliseconds it takes until the table shows again: 0, showing nothing, when
## the visuals have nothing to show.
@abstract func play(visuals: ArtistVisuals) -> int

## Moves the sequence on by the milliseconds since the last call; it hides
## itself once it has finished.
@abstract func advance(elapsed_milliseconds: int) -> void

@abstract func is_playing() -> bool
