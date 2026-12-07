@abstract
class_name AwakeningWorld
extends Resource

## One Artist's own world for their Ascension sequence: the backdrop that
## fills the screen, their awakening signature forming and moving, the
## character's landing, and the emblem on their "ASCENDED" banner. The
## sequence decides when each beat happens; a world only draws what each beat
## looks like for its Artist. Every drawing is worked out from the time given,
## so the same time always draws the same picture.

## Fills the whole screen with the world, `seconds` into the sequence.
@abstract func draw_backdrop(canvas: CanvasItem, screen: Vector2, seconds: float, palette: EffectPalette) -> void

## Draws the awakening signature, `formed` (0 to 1) of the way through forming
## and still moving after that.
@abstract func draw_signature(canvas: CanvasItem, screen: Vector2, seconds: float, formed: float, palette: EffectPalette) -> void

## Draws the light the signature gives off, on the additive layer above the
## character.
@abstract func draw_signature_light(canvas: CanvasItem, screen: Vector2, seconds: float, formed: float, palette: EffectPalette) -> void

## Draws what the character's landing throws up at `feet`, `since_landing`
## seconds after it.
@abstract func draw_landing(canvas: CanvasItem, feet: Vector2, since_landing: float, palette: EffectPalette) -> void

## Draws the Artist's emblem, `size` across, centred on `centre`.
@abstract func draw_emblem(canvas: CanvasItem, centre: Vector2, size: float, palette: EffectPalette) -> void
