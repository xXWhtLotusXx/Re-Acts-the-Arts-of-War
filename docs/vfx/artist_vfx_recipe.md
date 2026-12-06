# Artist VFX recipe

How every Artist's visual effects are designed and built, so each new Artist
gets results as polished and as consistent as the Calligrapher's and the
Dancer's. The maintainer's brief (2026-12-06): the effects must look "very
polished", be "true to each character", and be "cohesive. All of the VFX are
part of the same game." Everything is animated; nothing is a still image that
just appears.

## 1. The shared rules (never change per Artist)

- **Timing:** gather (0–12%), a two-frame ivory impact flash with a 1.15×
  overshoot (about 15%), an easing follow-through (15–45%), then the shape
  erodes away from a ragged edge (45–100%); never a plain fade. Common effects
  last 0.6–0.7 s; Masterpiece and Ascend up to 1.5 s.
- **Drawn on twos:** shapes move smoothly, but their ragged edges change 12
  times a second, like hand-drawn animation.
- **Layer stack:** light flash, core, body (in the Artist's colours), thrown-off
  pieces, a mark left on the table.
- **Shared colours:** ivory `#FFF6E0` for every impact flash and rim; gold
  `#FFC94A` only for Masterpiece and Ascend; red `#FF3B2F` for the heart of
  every hit.
- **Readability:** every shape has a body and a contrasting rim; the main read
  lies on the table; nothing thinner than 0.05 table units; the camera never
  moves.
- **Shared effects** (hit, Block, summon, vanish, Masterpiece, Ascend, Descend)
  take the acting Artist's colours.
- **Everything moves on the game's clock** (`advance()`), so recordings and
  tests are exact.

## 2. One sheet per Artist

Fill this in before making anything, from the Artist's cards, standees and
playmat (`assets/artists/<artist>/`) and their rules text
(`docs/artists/<artist>.md`):

| Field | The Calligrapher | The Dancer |
|---|---|---|
| Material | Ink on paper, laid on (darkens) | Water, glowing (adds light) |
| Palette | Ink `#140A1E`, violet `#8A4FE0`, paper ivory, seal vermilion `#C8283C`, cord accents blue `#3A7BE0`, green `#3FB37A`, purple `#A05AE8`, yellow `#F2C440` | Deep water `#0B3A4A`, cyan `#3FE0F0`, foam `#EAFBFF`, crimson `#E0482E`, koi gold `#F5B83A`, magenta `#E04AB8` |
| Signature motion | One confident brush stroke painted by a moving brush head, dry streaky tail | Flowing ribbons, spreading rings, fish swimming |
| Pieces | Ink teardrops that splat flat | Scale-shaped sparks, foam spray |
| Impact signature | Vermilion seal stamp | Splash crown and rings |
| Awakening signature | A giant ensō she paints herself | A whirlpool with three koi circling |
| Title emblem | Seal stamp | Water drop |

## 3. Concepts with Google Gemini (in the maintainer's browser)

Gemini Pro is on the maintainer's account. Concepts are viewed on screen; a
file is downloaded into the project only with the maintainer's approval
(name, source, size).

**Always give Gemini the real assets.** It is far more accurate with them:
- a frame of the actual table (a still from `build/table_match.mp4`) for any
  on-board effect;
- the Artist's two Ability card portraits (`cards/the_<artist>.jpg`,
  `cards/the_<artist>_ascended.jpg`) as references for who the character is.

**Lessons learned:**
- For a new pose, do **not** upload the standee art, and start a **fresh chat**:
  with the standee in view (or earlier versions in the conversation) Gemini
  copies its pose. Give only the card portraits, say "a brand-new pose that
  appears in neither card", and describe the action concretely.
- Say "keep them recognisable: same face, hair, outfit, weapon, colours" and
  list those features.
- To keep Artists cohesive, describe the second Artist's image as "exactly the
  same layout, beats and polish as your last image" and change only the
  signature.
- Rejected for Ascension: a diagonal "super move" band (reads as an attack;
  kept in mind for big attacks) and flipping the Ability card ("too on the nose
  and not gamified enough").
- **The awakening is its own scene, not an overlay.** The maintainer preferred
  the Calligrapher's clip, which "didn't show the board at all. Instead it
  created its own 'story'", over the Dancer's, whose board backdrop "took me
  out of the immersion". So the splash fills the whole screen with the Artist's
  own world (dark, atmospheric, in their palette), and never shows the table
  behind it.

### Prompt templates

**On-board effect (still):**
> Using this frame of the actual game table, create an image of the
> <Artist>'s <effect> landing on one square, in a polished cel-shaded anime
> effect style with ragged, hand-drawn edges: <material and motion from the
> sheet>, <pieces>, <impact signature>, ivory `#FFF6E0` impact flash and rim.
> Same weight and style as the other Artists' effects. No text.

**Awakening splash (still):** fresh chat, attach the two card portraits.
> Create a 16:9 video game "Awakening" splash image for this character. The
> attached cards show who they are: keep them recognisable (<features>). Draw
> them in a brand-new pose that appears in neither card: <concrete action tied
> to the awakening signature>, seen from a dramatic angle, eyes glowing faintly
> gold. Background: the Artist's own world, full screen (<a dark, atmospheric
> setting in their palette>), never a game table; warm gold `#FFC94A` sparks
> streaking inward. Lower right: a gold-and-ivory title banner reading
> "ASCENDED" with <title emblem>. High quality anime key-art, cel-shaded,
> polished, readable on a TV.

**Awakening splash (motion reference, 6 s video):** Gemini's Create video
tool, fresh chat, the same two references.
> A 6-second 16:9 animated "Awakening" splash ... set in the Artist's own
> world, full screen, never showing a game table. Beats: 0–1 s the signature
> forms (<painted / flowing / ...>, visibly animated); 1–3 s the character
> enters in the new pose; 3–5 s gold sparks stream inward, the ASCENDED banner
> slams in with the emblem, the character holds with gentle motion while the
> signature keeps moving; 5–6 s a white-gold flash wipes the screen.

## 4. The Ascension sequence in the game

**One rhythm for every Artist** (the maintainer, 2026-12-06: the in-game
effects should be "similar in animation length and similar in key moments as
far as rhythm and cadence"). Each Artist's awakening has the same total length
and hits the same beats at the same times; only what happens inside each beat
is their own. The same holds for the card effects: effects of the same kind
(a strike, a move, a summon) last about as long and peak at the same moment,
whichever Artist plays them.

| Time | Beat | Shared | Each Artist's own |
|---|---|---|---|
| 0.0–0.3 s | Wipe into their world | The wipe's speed and easing | Their world's backdrop |
| 0.3–1.2 s | The signature forms | Its length; it is fully formed at 1.2 s | The signature (the ensō painted, the whirlpool rising) |
| 1.2–2.4 s | The character enters | The entry lands at 2.0 s, the eyes ignite at 2.2 s | Their pose and motion |
| 2.4–3.6 s | Gold rushes in, banner slams down | The banner lands at 2.6 s with the impact flash; the gold sparks | Their emblem on the banner |
| 3.6–4.6 s | Hold | Everything keeps moving (no still frame) | Their secondary motion (hair, sash, ink, water, fish) |
| 4.6–5.0 s | White-gold flash back to the table | The flash | — |
| 5.0–6.0 s | The gold column on their standee | Its length and timing | Their colours in the outer sparks |

These times are the starting point; once the first two are built and
recorded, tune them once for both Artists together, then copy the result to
every later Artist.

1. A quick wipe takes the whole screen into the Artist's own world (the table
   is not shown during the splash).
2. The Artist's awakening signature forms, animated (painted, flowing, ...).
3. The character enters in their awakening pose (art on its own transparent
   layer), with secondary motion; gold sparks stream inward.
4. The "ASCENDED" banner slams in with the Artist's emblem; a short hold while
   everything keeps moving.
5. A white-gold flash returns to the table; the gold column erupts on the
   standee.

The beats, timing, banner and gold are shared; the signature, colours,
material and character art are each Artist's own.
