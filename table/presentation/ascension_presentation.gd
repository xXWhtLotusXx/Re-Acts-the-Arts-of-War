@abstract
class_name AscensionPresentation
extends CanvasLayer

## The full-screen awakening an Artist gets when they Ascend: a wipe into the
## Artist's own world (the table is not shown), their signature forming, the
## character entering, the "ASCENDED" banner, then a white-gold flash back to
## the table (docs/vfx/artist_vfx_recipe.md, section 4). Stepped only by
## advance(), like every effect.

## Starts the sequence for the Artist with these visuals. Returns how many
## milliseconds it takes until the table shows again.
@abstract func play(visuals: ArtistVisuals) -> int

## Moves the sequence on by the milliseconds since the last call; it hides
## itself once it has finished.
@abstract func advance(elapsed_milliseconds: int) -> void

@abstract func is_playing() -> bool
